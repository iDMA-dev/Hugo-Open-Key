#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Hugo Open Key — Safe Transactional macOS Installer & Recovery Tool
# Guarantees:
# 1. Pre-flight disk, write-permission, SHA-256, Universal & codesign verification
#    BEFORE stopping the running IME.
# 2. Distinguishes startup states: active | waiting_permission | init_failed.
# 3. Deletes backup ONLY AFTER exact PID + canonical path + version reaches
#    status=active (CGEventTap initialized and ready to type).
# 4. Preserves backup & recoverability (--rollback / Menu Bar) if user waits
#    long, denies permission, cancels, or new app exits early.
# 5. Reports old version restored ONLY AFTER old bundle is confirmed reopened.
# ==============================================================================

REPO="${REPO:-iDMA-dev/Hugo-Open-Key}"
RELEASE_API_URL="${RELEASE_API_URL:-https://api.github.com/repos/${REPO}/releases/latest}"
APP_NAME="HugoOpenKey.app"
BUNDLE_ID="com.hugo.openkey"
MIN_FREE_KB="${MIN_FREE_KB:-61440}" # 60 MB minimum free disk space
SKIP_LAUNCH="${SKIP_LAUNCH:-0}"
READY_STATE_FILE="${HUGO_OPENKEY_READY_STATE_FILE:-${HOME}/Library/Application Support/HugoOpenKey/ready-state.txt}"
STARTUP_TICKS="${HUGO_STARTUP_TICKS:-75}"           # 75 * 0.2s = 15s initial launch window
PERMISSION_WAIT_TICKS="${HUGO_PERMISSION_WAIT_TICKS:-300}" # 300 * 0.2s = 60s permission wait window
RELAUNCH_MAX_TICKS="${HUGO_RELAUNCH_GRACE_TICKS:-40}" # 40 * 0.2s = 8s relaunch_ax handoff grace window
if [[ "${STARTUP_TICKS}" -ge 50 ]] 2>/dev/null; then
  LAUNCH_GRACE_TICKS=25
else
  LAUNCH_GRACE_TICKS=$((STARTUP_TICKS / 2))
  [[ "${LAUNCH_GRACE_TICKS}" -lt 6 ]] && LAUNCH_GRACE_TICKS=6
fi

ROLLBACK_MODE=0
if [[ "${1:-}" == "--rollback" ]] || [[ "${1:-}" == "--restore-backup" ]]; then
  ROLLBACK_MODE=1
elif [[ $# -gt 0 ]]; then
  echo "Cách dùng: $0 [--rollback]" >&2
  exit 1
fi

TMP_DIR="$(mktemp -d /tmp/hugo-openkey-install.XXXXXX)"
MOUNT_POINT="${TMP_DIR}/mnt"
STAGE_APP=""
BACKUP_APP=""
BACKUP_META=""
ROLLBACK_LOCK=""
DEST_APP=""
DEST_REAL=""
WAS_RUNNING=0
HAD_OLD_BACKUP=0
OLD_SHORT_VER=""
OLD_BUILD_VER=""
STOPPED_OLD_APP=0
SWAP_COMMITTED=0
PRESERVE_BACKUP_ON_EXIT=0
ROLLBACK_EXECUTED=0
ORIGIN_VERIFIED=0

list_bundle_pids() {
  local bundle_dir="$1"
  if [[ ! -d "${bundle_dir}" ]]; then
    return 0
  fi
  local canon_dir
  canon_dir="$(cd "${bundle_dir}" 2>/dev/null && pwd -P || true)"
  if [[ -z "${canon_dir}" ]]; then
    return 0
  fi
  local target_exec="${canon_dir}/Contents/MacOS/HugoOpenKey"
  /bin/ps -ww -u "$(id -u)" -o pid=,comm= 2>/dev/null | awk -v t="${target_exec}" '
    {
      pid = $1;
      sub(/^[[:space:]]*[0-9]+[[:space:]]+/, "", $0);
      if ($0 == t) print pid;
    }
  '
}

inspect_bundle_readiness() {
  local target_real="$1"
  local target_short="$2"
  local target_build="$3"
  local target_exec="${target_real}/Contents/MacOS/HugoOpenKey"

  if [[ ! -f "${READY_STATE_FILE}" ]]; then
    echo "unmatched:"
    return 0
  fi

  local r_pid r_status r_path r_short r_build proc_comm
  r_pid="$(sed -n 's/^pid=//p' "${READY_STATE_FILE}" | head -n 1)"
  r_status="$(sed -n 's/^status=//p' "${READY_STATE_FILE}" | head -n 1)"
  r_path="$(sed -n 's/^bundle_path=//p' "${READY_STATE_FILE}" | head -n 1)"
  r_short="$(sed -n 's/^short_version=//p' "${READY_STATE_FILE}" | head -n 1)"
  r_build="$(sed -n 's/^bundle_version=//p' "${READY_STATE_FILE}" | head -n 1)"

  if [[ ! "${r_pid}" =~ ^[0-9]+$ ]] || \
     [[ "${r_path}" != "${target_real}" ]] || \
     [[ "${r_short}" != "${target_short}" ]] || \
     [[ "${r_build}" != "${target_build}" ]]; then
    echo "unmatched:"
    return 0
  fi

  if ! kill -0 "${r_pid}" 2>/dev/null; then
    if [[ "${r_status}" == "relaunching_ax" ]]; then
      echo "relaunching_ax_handoff:${r_pid}"
      return 0
    fi
    echo "unmatched:"
    return 0
  fi

  proc_comm="$(/bin/ps -ww -p "${r_pid}" -o comm= 2>/dev/null || true)"
  if [[ "${proc_comm}" != "${target_exec}" ]]; then
    if [[ "${r_status}" == "relaunching_ax" ]]; then
      echo "relaunching_ax_handoff:${r_pid}"
      return 0
    fi
    echo "unmatched:"
    return 0
  fi

  if [[ -z "${r_status}" ]]; then
    r_status="legacy_ready"
  fi
  echo "${r_status}:${r_pid}"
}

reopen_and_verify_previous_bundle() {
  local app_path="$1"
  local exp_old_short="$2"
  local exp_old_build="$3"

  if [[ ! -d "${app_path}" ]]; then
    return 1
  fi
  local canon_app
  canon_app="$(cd "${app_path}" 2>/dev/null && pwd -P || true)"
  if [[ -z "${canon_app}" ]]; then
    return 1
  fi

  if [[ -z "${exp_old_short}" ]]; then
    exp_old_short="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "${canon_app}/Contents/Info.plist" 2>/dev/null || true)"
  fi
  if [[ -z "${exp_old_build}" ]]; then
    exp_old_build="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "${canon_app}/Contents/Info.plist" 2>/dev/null || true)"
  fi

  rm -f "${READY_STATE_FILE}" 2>/dev/null || true
  local open_ok=0
  if [[ -n "${HUGO_OPENKEY_READY_STATE_FILE:-}" ]]; then
    /usr/bin/open --env "HUGO_OPENKEY_READY_STATE_FILE=${READY_STATE_FILE}" -n "${canon_app}" 2>/dev/null && open_ok=1 || open_ok=0
  else
    /usr/bin/open -n "${canon_app}" 2>/dev/null && open_ok=1 || open_ok=0
  fi
  if [[ "${open_ok}" -ne 1 ]]; then
    return 1
  fi

  local res st rpid res2
  for _ in $(seq 1 40); do
    sleep 0.2
    res="$(inspect_bundle_readiness "${canon_app}" "${exp_old_short}" "${exp_old_build}")"
    st="${res%%:*}"
    rpid="${res#*:}"
    if [[ "${st}" == "active" ]] || [[ "${st}" == "legacy_ready" ]]; then
      sleep 0.4
      res2="$(inspect_bundle_readiness "${canon_app}" "${exp_old_short}" "${exp_old_build}")"
      if [[ "${res2%%:*}" == "${st}" ]] && [[ "${res2#*:}" == "${rpid}" ]]; then
        return 0
      fi
    elif [[ "${st}" == "init_failed" ]]; then
      return 1
    fi
  done

  return 1
}

perform_verified_rollback() {
  local reason_label="${1:-}"
  local force_reopen="${2:-0}"

  if [[ "${ROLLBACK_EXECUTED}" -eq 1 ]]; then
    return 0
  fi
  ROLLBACK_EXECUTED=1

  local lock_acquired=0
  if [[ -n "${ROLLBACK_LOCK}" ]]; then
    if ! mkdir "${ROLLBACK_LOCK}" 2>/dev/null; then
      echo "==> Tiến trình khôi phục khác đang xử lý — bỏ qua thao tác trùng lặp." >&2
      return 0
    fi
    lock_acquired=1
  fi

  if [[ -n "${STAGE_APP}" ]] && [[ -e "${STAGE_APP}" ]]; then
    rm -rf "${STAGE_APP}" 2>/dev/null || true
  fi

  local rollback_rc=0
  if [[ -n "${BACKUP_APP}" ]] && [[ -d "${BACKUP_APP}" ]]; then
    if [[ -n "${reason_label}" ]]; then
      echo "==> ${reason_label}" >&2
    fi
    echo "==> Đang khôi phục phiên bản cũ từ bản sao lưu an toàn..." >&2
    if [[ -n "${DEST_APP}" ]] && [[ -d "${DEST_APP}" ]]; then
      for p in $(list_bundle_pids "${DEST_APP}"); do
        kill -TERM "${p}" 2>/dev/null || true
      done
      for _ in $(seq 1 20); do
        [[ -z "$(list_bundle_pids "${DEST_APP}")" ]] && break
        sleep 0.1
      done
      rm -rf "${DEST_APP}" 2>/dev/null || true
    fi

    if ! mv "${BACKUP_APP}" "${DEST_APP}"; then
      echo "LỖI KHÔI PHỤC: Không thể di chuyển bản sao lưu ${BACKUP_APP} về ${DEST_APP} (bản sao lưu vẫn được giữ nguyên)." >&2
      [[ "${lock_acquired}" -eq 1 ]] && rmdir "${ROLLBACK_LOCK}" 2>/dev/null || true
      return 1
    fi

    local restored_real
    restored_real="$(cd "${DEST_APP}" 2>/dev/null && pwd -P || echo "${DEST_APP}")"
    if [[ "${SKIP_LAUNCH}" -eq 0 ]] && { [[ "${WAS_RUNNING}" -eq 1 ]] || [[ "${force_reopen}" -eq 1 ]]; }; then
      if reopen_and_verify_previous_bundle "${DEST_APP}" "${OLD_SHORT_VER}" "${OLD_BUILD_VER}"; then
        rm -f "${BACKUP_META}" 2>/dev/null || true
        echo "==> Đã khôi phục và mở lại phiên bản cũ thành công: ${restored_real} v${OLD_SHORT_VER} (build ${OLD_BUILD_VER})." >&2
        rollback_rc=0
      else
        echo "LỖI KHÔI PHỤC: Đã trả gói phiên bản cũ về ${restored_real} nhưng KHÔNG thể mở lại phiên bản cũ thành công. Vui lòng kiểm tra và mở lại thủ công." >&2
        rollback_rc=1
      fi
    else
      rm -f "${BACKUP_META}" 2>/dev/null || true
      echo "==> Đã hoàn tác tệp gói ứng dụng cũ tại ${restored_real} (chưa mở lại tự động)." >&2
      rollback_rc=0
    fi
  elif [[ "${STOPPED_OLD_APP}" -eq 1 ]] && [[ -n "${DEST_APP}" ]] && [[ -d "${DEST_APP}" ]]; then
    if [[ "${WAS_RUNNING}" -eq 1 ]] && [[ "${SKIP_LAUNCH}" -eq 0 ]]; then
      if reopen_and_verify_previous_bundle "${DEST_APP}" "${OLD_SHORT_VER}" "${OLD_BUILD_VER}"; then
        echo "==> Đã khôi phục và mở lại phiên bản cũ thành công sau khi nâng cấp bị huỷ." >&2
        rollback_rc=0
      else
        echo "LỖI KHÔI PHỤC: Không thể mở lại phiên bản cũ tại ${DEST_APP} sau khi nâng cấp bị gián đoạn." >&2
        rollback_rc=1
      fi
    fi
  fi

  [[ "${lock_acquired}" -eq 1 ]] && rmdir "${ROLLBACK_LOCK}" 2>/dev/null || true
  return "${rollback_rc}"
}

rollback_if_needed() {
  if [[ "${SWAP_COMMITTED}" -eq 0 ]] && [[ "${PRESERVE_BACKUP_ON_EXIT}" -eq 0 ]]; then
    perform_verified_rollback "" 0 || true
  elif [[ "${PRESERVE_BACKUP_ON_EXIT}" -eq 1 ]] && [[ -n "${STAGE_APP}" ]] && [[ -e "${STAGE_APP}" ]]; then
    rm -rf "${STAGE_APP}" 2>/dev/null || true
  fi
}

on_interrupt_signal() {
  PRESERVE_BACKUP_ON_EXIT=0
  echo "" >&2
  echo "LỖI: Thao tác cài đặt đã bị huỷ bởi người dùng — thực hiện khôi phục phiên bản cũ..." >&2
  exit 130
}

cleanup() {
  rollback_if_needed
  if [[ -d "${MOUNT_POINT}" ]]; then
    hdiutil detach "${MOUNT_POINT}" -quiet 2>/dev/null || true
  fi
  rm -rf "${TMP_DIR}" 2>/dev/null || true
}
trap cleanup EXIT
trap on_interrupt_signal INT TERM

verify_sha256_against_file() {
  local dmg_path="$1"
  local dmg_basename="$2"
  local sha_file="$3"

  if [[ ! -s "${sha_file}" ]]; then
    echo "LỖI: Không tìm thấy hoặc tệp SHA256SUMS.txt rỗng — dừng cài đặt trước khi thay thế." >&2
    exit 1
  fi
  local expected_sha
  expected_sha="$(awk -v f="${dmg_basename}" '$2 == f || $2 == ("*" f) {print tolower($1); exit}' "${sha_file}")"
  if [[ ! "${expected_sha}" =~ ^[0-9a-f]{64}$ ]]; then
    echo "LỖI: Không tìm thấy mã băm SHA-256 hợp lệ cho '${dmg_basename}' trong SHA256SUMS.txt — dừng cài đặt." >&2
    exit 1
  fi
  local actual_sha
  actual_sha="$(shasum -a 256 "${dmg_path}" | awk '{print tolower($1)}')"
  if [[ "${actual_sha}" != "${expected_sha}" ]]; then
    echo "LỖI: Mã băm SHA-256 không khớp (dự kiến: ${expected_sha}, thực tế: ${actual_sha}) — dừng cài đặt." >&2
    exit 1
  fi
}

# 1. Resolve destination directory and check write permission
if [[ -n "${DEST_DIR:-}" ]]; then
  if [[ ! -d "${DEST_DIR}" ]] || [[ ! -w "${DEST_DIR}" ]]; then
    echo "LỖI: Không có quyền ghi vào thư mục cài đặt: ${DEST_DIR}. Phiên bản hiện tại được giữ nguyên." >&2
    exit 1
  fi
else
  if [[ -w "/Applications" ]]; then
    DEST_DIR="/Applications"
  elif mkdir -p "${HOME}/Applications" 2>/dev/null && [[ -w "${HOME}/Applications" ]]; then
    DEST_DIR="${HOME}/Applications"
  else
    echo "LỖI: Không có quyền ghi vào /Applications hoặc ~/Applications." >&2
    exit 1
  fi
fi

DEST_DIR_REAL="$(cd "${DEST_DIR}" && pwd -P)"
DEST_APP="${DEST_DIR_REAL}/${APP_NAME}"
STAGE_APP="${DEST_DIR_REAL}/.HugoOpenKey.stage.$$.app"
BACKUP_APP="${DEST_DIR_REAL}/.HugoOpenKey.backup.app"
BACKUP_META="${DEST_DIR_REAL}/.HugoOpenKey.backup.meta"
ROLLBACK_LOCK="${DEST_DIR_REAL}/.HugoOpenKey.rollback.lock"

# Explicit --rollback mode: restore preserved backup and report restored ONLY if reopen succeeds
if [[ "${ROLLBACK_MODE}" -eq 1 ]]; then
  SWAP_COMMITTED=1 # Disable auto-trap rollback; we run explicit rollback below
  if [[ ! -d "${BACKUP_APP}" ]]; then
    echo "LỖI: Không tìm thấy bản sao lưu chờ khôi phục tại: ${BACKUP_APP}" >&2
    exit 1
  fi
  BACKUP_BID="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "${BACKUP_APP}/Contents/Info.plist" 2>/dev/null || true)"
  OLD_SHORT_VER="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "${BACKUP_APP}/Contents/Info.plist" 2>/dev/null || true)"
  OLD_BUILD_VER="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "${BACKUP_APP}/Contents/Info.plist" 2>/dev/null || true)"
  if [[ "${BACKUP_BID}" != "${BUNDLE_ID}" ]] || [[ -z "${OLD_SHORT_VER}" ]]; then
    echo "LỖI: Gói sao lưu tại ${BACKUP_APP} không hợp lệ (${BACKUP_BID})." >&2
    exit 1
  fi
  WAS_RUNNING=1
  if perform_verified_rollback "Khôi phục theo yêu cầu người dùng (--rollback)..." 1; then
    exit 0
  else
    exit 1
  fi
fi

FREE_KB="$(df -Pk "${DEST_DIR_REAL}" | awk 'NR==2 {print $4}')"
if [[ -n "${FREE_KB}" ]] && [[ "${FREE_KB}" -lt "${MIN_FREE_KB}" ]]; then
  echo "LỖI: Không đủ dung lượng trống tại ${DEST_DIR_REAL} (còn ${FREE_KB} KB, cần tối thiểu ${MIN_FREE_KB} KB)." >&2
  exit 1
fi

# 2. Obtain DMG & strictly verify SHA-256 checksum BEFORE touching running app
DMG_FILE="${TMP_DIR}/HugoOpenKey.dmg"
if [[ -n "${LOCAL_DMG:-}" ]]; then
  if [[ ! -f "${LOCAL_DMG}" ]]; then
    echo "LỖI: Không tìm thấy tệp DMG cục bộ: ${LOCAL_DMG}" >&2
    exit 1
  fi
  DMG_BASENAME="$(basename "${LOCAL_DMG}")"
  cp "${LOCAL_DMG}" "${DMG_FILE}"

  if [[ -n "${SHA256_FILE:-}" ]]; then
    echo "==> Đang kiểm tra mã băm toàn vẹn SHA-256 cho gói DMG cục bộ..."
    verify_sha256_against_file "${DMG_FILE}" "${DMG_BASENAME}" "${SHA256_FILE}"
    ORIGIN_VERIFIED=1
  elif [[ -n "${EXPECTED_SHA256:-}" ]]; then
    EXPECTED_LOWER="$(printf '%s' "${EXPECTED_SHA256}" | tr '[:upper:]' '[:lower:]')"
    ACTUAL_LOWER="$(shasum -a 256 "${DMG_FILE}" | awk '{print tolower($1)}')"
    if [[ ! "${EXPECTED_LOWER}" =~ ^[0-9a-f]{64}$ ]] || [[ "${ACTUAL_LOWER}" != "${EXPECTED_LOWER}" ]]; then
      echo "LỖI: Mã băm SHA-256 không khớp với EXPECTED_SHA256 — dừng cài đặt." >&2
      exit 1
    fi
    ORIGIN_VERIFIED=1
  elif [[ "${REQUIRE_SHA256:-0}" -eq 1 ]]; then
    echo "LỖI: Yêu cầu kiểm tra checksum (REQUIRE_SHA256=1) nhưng thiếu SHA256_FILE / EXPECTED_SHA256 — dừng cài đặt." >&2
    exit 1
  fi
else
  echo "==> Đang kiểm tra phiên bản Hugo Open Key mới nhất từ GitHub (${REPO})..."
  CURL_PROTO_ARGS=()
  if [[ "${RELEASE_API_URL}" != file://* ]]; then
    CURL_PROTO_ARGS=(--proto '=https' --proto-redir '=https')
  fi
  API_JSON="$(curl -fsSL ${CURL_PROTO_ARGS[@]+"${CURL_PROTO_ARGS[@]}"} --connect-timeout 8 --max-time 20 "${RELEASE_API_URL}")"
  URLS_OUT="$(python3 - "${RELEASE_API_URL}" "${API_JSON}" <<'PYEOF'
import json, sys, urllib.parse
api_url, raw = sys.argv[1], sys.argv[2]
allow_file = api_url.startswith("file://")
data = json.loads(raw)
assets = data.get("assets") or []
dmg_url = ""
sha_url = ""
def is_allowed(url):
    p = urllib.parse.urlparse(url)
    if p.scheme == "file":
        return allow_file
    if p.scheme == "https" and p.netloc in ("github.com", "objects.githubusercontent.com"):
        return True
    return False
for a in assets:
    u = str(a.get("browser_download_url") or "")
    if not u or not is_allowed(u):
        continue
    if u.endswith("macOS-Universal.dmg") and not dmg_url:
        dmg_url = u
    elif (a.get("name") == "SHA256SUMS.txt" or u.endswith("/SHA256SUMS.txt")) and not sha_url:
        sha_url = u
print(dmg_url)
print(sha_url)
PYEOF
)"
  DMG_URL="$(printf '%s\n' "${URLS_OUT}" | sed -n '1p')"
  SHA_URL="$(printf '%s\n' "${URLS_OUT}" | sed -n '2p')"

  if [[ -z "${DMG_URL}" ]]; then
    echo "LỖI: Không tìm thấy gói macOS-Universal.dmg trong bản phát hành mới nhất." >&2
    exit 1
  fi
  if [[ -z "${SHA_URL}" ]]; then
    echo "LỖI: Bản phát hành thiếu tệp SHA256SUMS.txt bắt buộc — dừng cài đặt trước khi thay thế." >&2
    exit 1
  fi

  DMG_BASENAME="$(basename "${DMG_URL}")"
  echo "==> Đang tải gói cài đặt: ${DMG_URL}"
  curl -fSL ${CURL_PROTO_ARGS[@]+"${CURL_PROTO_ARGS[@]}"} --connect-timeout 8 --max-time 180 "${DMG_URL}" -o "${DMG_FILE}"

  echo "==> Đang tải và xác minh bắt buộc SHA-256 từ: ${SHA_URL}"
  curl -fsSL ${CURL_PROTO_ARGS[@]+"${CURL_PROTO_ARGS[@]}"} --connect-timeout 8 --max-time 20 "${SHA_URL}" -o "${TMP_DIR}/SHA256SUMS.txt"
  verify_sha256_against_file "${DMG_FILE}" "${DMG_BASENAME}" "${TMP_DIR}/SHA256SUMS.txt"
  ORIGIN_VERIFIED=1
fi

# 3. Mount DMG and validate staged bundle integrity & origin BEFORE stopping existing HugoOpenKey or re-signing
mkdir -p "${MOUNT_POINT}"
hdiutil attach -nobrowse -readonly -mountpoint "${MOUNT_POINT}" "${DMG_FILE}" >/dev/null
SRC_APP="${MOUNT_POINT}/${APP_NAME}"

if [[ ! -d "${SRC_APP}" ]]; then
  echo "LỖI: Không tìm thấy ${APP_NAME} bên trong gói .dmg." >&2
  exit 1
fi

rm -rf "${STAGE_APP}"
ditto "${SRC_APP}" "${STAGE_APP}"
hdiutil detach "${MOUNT_POINT}" -quiet 2>/dev/null || true
rmdir "${MOUNT_POINT}" 2>/dev/null || true

STAGE_EXEC="${STAGE_APP}/Contents/MacOS/HugoOpenKey"
STAGE_PLIST="${STAGE_APP}/Contents/Info.plist"
STAGE_BID="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "${STAGE_PLIST}" 2>/dev/null || true)"
EXPECTED_SHORT_VER="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "${STAGE_PLIST}" 2>/dev/null || true)"
EXPECTED_BUILD_VER="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "${STAGE_PLIST}" 2>/dev/null || true)"

if [[ "${STAGE_BID}" != "${BUNDLE_ID}" ]] || [[ -z "${EXPECTED_SHORT_VER}" ]] || [[ -z "${EXPECTED_BUILD_VER}" ]] || [[ ! -x "${STAGE_EXEC}" ]]; then
  echo "LỖI: Bundle ứng dụng mới không hợp lệ (${STAGE_BID}, version=${EXPECTED_SHORT_VER}/${EXPECTED_BUILD_VER}). Đã huỷ cài đặt." >&2
  exit 1
fi

ARCHS="$(lipo -archs "${STAGE_EXEC}" 2>/dev/null || true)"
if [[ "${REQUIRE_UNIVERSAL:-1}" -eq 1 ]]; then
  if [[ "${ARCHS}" != *"arm64"* ]] || [[ "${ARCHS}" != *"x86_64"* ]]; then
    echo "LỖI: Binary thiếu kiến trúc Universal (yêu cầu arm64 + x86_64, thực tế: ${ARCHS}). Đã huỷ cài đặt." >&2
    exit 1
  fi
fi

# Verify incoming bundle signature, identifier, and configured Developer ID + Team ID FIRST (before stopping existing app!)
if ! codesign --verify --deep --strict "${STAGE_APP}" 2>/dev/null; then
  echo "LỖI: Chữ ký gốc của gói ứng dụng bị hỏng hoặc đã bị sửa đổi — dừng cài đặt." >&2
  exit 1
fi

CS_DETAILS="$(codesign -dvvv "${STAGE_APP}" 2>&1 || true)"
CS_IDENTIFIER="$(printf '%s\n' "${CS_DETAILS}" | sed -n 's/^Identifier=//p' | head -n 1)"
if [[ "${CS_IDENTIFIER}" != "${BUNDLE_ID}" ]]; then
  echo "LỖI: Định danh chữ ký mã (${CS_IDENTIFIER}) không khớp '${BUNDLE_ID}' — dừng cài đặt." >&2
  exit 1
fi

STAGE_IS_ADHOC=0
if printf '%s\n' "${CS_DETAILS}" | grep -q '^Signature=adhoc'; then
  STAGE_IS_ADHOC=1
fi

REQ_TEAM_ID="${EXPECTED_TEAM_ID:-}"
if [[ -z "${REQ_TEAM_ID}" ]] && [[ -d "${DEST_APP}" ]]; then
  DEST_CS="$(codesign -dvvv "${DEST_APP}" 2>&1 || true)"
  DEST_CFG_TID="$(/usr/libexec/PlistBuddy -c 'Print :HugoExpectedTeamIdentifier' "${DEST_APP}/Contents/Info.plist" 2>/dev/null || true)"
  DEST_CFG_TID="$(printf '%s' "${DEST_CFG_TID}" | tr -d '[:space:]')"
  if [[ -n "${DEST_CFG_TID}" ]] && [[ "${DEST_CFG_TID}" != '$('* ]] && [[ "${DEST_CFG_TID}" != '${'* ]]; then
    REQ_TEAM_ID="${DEST_CFG_TID}"
  fi
  if printf '%s\n' "${DEST_CS}" | grep -q '^Authority=Developer ID Application:'; then
    DEST_LIVE_TID="$(printf '%s\n' "${DEST_CS}" | sed -n 's/^TeamIdentifier=//p' | head -n 1)"
    if [[ -n "${DEST_LIVE_TID}" ]] && [[ "${DEST_LIVE_TID}" != "not set" ]]; then
      if [[ -n "${REQ_TEAM_ID}" ]] && [[ "${REQ_TEAM_ID}" != "${DEST_LIVE_TID}" ]]; then
        echo "LỖI: Team ID cấu hình (${REQ_TEAM_ID}) xung đột với Team ID Developer ID đang cài (${DEST_LIVE_TID}) — dừng cài đặt." >&2
        exit 1
      fi
      REQ_TEAM_ID="${DEST_LIVE_TID}"
    fi
  fi
fi

if [[ -n "${REQ_TEAM_ID}" ]]; then
  if [[ ! "${REQ_TEAM_ID}" =~ ^[A-Z0-9]{10}$ ]]; then
    echo "LỖI: Team ID cấu hình '${REQ_TEAM_ID}' không đúng chuẩn 10 ký tự Apple Team ID — dừng cài đặt." >&2
    exit 1
  fi
  DEVID_REQ="identifier \"${BUNDLE_ID}\" and anchor apple generic and certificate 1[field.1.2.840.113635.100.6.2.6] /* exists */ and certificate leaf[field.1.2.840.113635.100.6.1.13] /* exists */ and certificate leaf[subject.OU] = \"${REQ_TEAM_ID}\""
  if ! codesign --verify --deep --strict -R="${DEVID_REQ}" "${STAGE_APP}" 2>/dev/null; then
    echo "LỖI: Gói cập nhật không khớp chữ ký Developer ID của nhà phát hành (Team ID ${REQ_TEAM_ID}) — dừng cài đặt và giữ nguyên bản cũ." >&2
    exit 1
  fi
  ORIGIN_VERIFIED=1
elif [[ "${STAGE_IS_ADHOC}" -eq 0 ]]; then
  if printf '%s\n' "${CS_DETAILS}" | grep -q '^Authority=Developer ID Application:'; then
    STAGE_TID="$(printf '%s\n' "${CS_DETAILS}" | sed -n 's/^TeamIdentifier=//p' | head -n 1)"
    DEVID_ANY_REQ="identifier \"${BUNDLE_ID}\" and anchor apple generic and certificate 1[field.1.2.840.113635.100.6.2.6] /* exists */ and certificate leaf[field.1.2.840.113635.100.6.1.13] /* exists */ and certificate leaf[subject.OU] = \"${STAGE_TID}\""
    if [[ ! "${STAGE_TID}" =~ ^[A-Z0-9]{10}$ ]] || ! codesign --verify --deep --strict -R="${DEVID_ANY_REQ}" "${STAGE_APP}" 2>/dev/null; then
      echo "LỖI: Gói ứng dụng khai báo Developer ID nhưng không vượt qua xác minh chuỗi chứng chỉ Apple — dừng cài đặt." >&2
      exit 1
    fi
    ORIGIN_VERIFIED=1
  elif ! printf '%s\n' "${CS_DETAILS}" | grep -q '^Authority=Hugo Open Key Code Signing$'; then
    echo "LỖI: Gói ứng dụng được ký bởi chứng chỉ không nhận diện được — dừng cài đặt." >&2
    exit 1
  fi
fi

# Strip extended attributes / quarantine ONLY after origin + signature checks succeeded!
if [[ "${ORIGIN_VERIFIED}" -eq 1 ]]; then
  xattr -cr "${STAGE_APP}" 2>/dev/null || true
fi

# Preserve Developer ID (and any non-adhoc publisher signature) untouched!
# ONLY apply local Keychain certificate when incoming bundle is ad-hoc and no Developer ID Team ID is active.
if [[ "${STAGE_IS_ADHOC}" -eq 1 ]] && [[ -z "${REQ_TEAM_ID}" ]]; then
  PERSISTENT_SHA1="$(/usr/bin/security find-identity -v -p codesigning 2>/dev/null | grep '"Hugo Open Key Code Signing"' | awk '{print $2}' | head -n 1 || true)"
  if [[ -n "${PERSISTENT_SHA1}" ]]; then
    if [[ "${ORIGIN_VERIFIED}" -eq 1 ]]; then
      echo "==> Gói ad-hoc đã xác minh toàn vẹn & nguồn gốc — ký lại bằng chứng chỉ Keychain 'Hugo Open Key Code Signing' để giữ quyền Trợ năng..."
      codesign --force --deep --sign "${PERSISTENT_SHA1}" "${STAGE_APP}"
      codesign --verify --deep --strict "${STAGE_APP}"
    else
      echo "==> Bỏ qua tự động ký Keychain vì gói DMG cục bộ chưa kèm tệp SHA256SUMS.txt xác minh nguồn gốc."
    fi
  fi
else
  echo "==> Giữ nguyên 100% chữ ký gốc của gói cài đặt (không ký đè bằng chứng chỉ cục bộ)."
fi

# 4. Inspect any existing uncommitted backup BEFORE stopping current DEST_APP
if [[ -d "${BACKUP_APP}" ]]; then
  EXISTING_BACKUP_BID="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "${BACKUP_APP}/Contents/Info.plist" 2>/dev/null || true)"
  if [[ "${EXISTING_BACKUP_BID}" == "${BUNDLE_ID}" ]]; then
    HAD_OLD_BACKUP=1
    OLD_SHORT_VER="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "${BACKUP_APP}/Contents/Info.plist" 2>/dev/null || true)"
    OLD_BUILD_VER="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "${BACKUP_APP}/Contents/Info.plist" 2>/dev/null || true)"
    if [[ -f "${BACKUP_META}" ]] && grep -q '^was_running=1$' "${BACKUP_META}" 2>/dev/null; then
      WAS_RUNNING=1
    fi
  else
    rm -rf "${BACKUP_APP}" 2>/dev/null || true
  fi
elif [[ -d "${DEST_APP}" ]]; then
  OLD_SHORT_VER="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' "${DEST_APP}/Contents/Info.plist" 2>/dev/null || true)"
  OLD_BUILD_VER="$(/usr/libexec/PlistBuddy -c 'Print :CFBundleVersion' "${DEST_APP}/Contents/Info.plist" 2>/dev/null || true)"
fi

# 5. Stop ONLY the existing HugoOpenKey instance at DEST_APP (never touch processes from other paths)
OLD_PIDS="$(list_bundle_pids "${DEST_APP}")"
if [[ -n "${OLD_PIDS}" ]]; then
  WAS_RUNNING=1
  STOPPED_OLD_APP=1
  for p in ${OLD_PIDS}; do
    kill -TERM "${p}" 2>/dev/null || true
  done
  for _ in $(seq 1 25); do
    REMAINING="$(list_bundle_pids "${DEST_APP}")"
    [[ -z "${REMAINING}" ]] && break
    sleep 0.12
  done
  REMAINING="$(list_bundle_pids "${DEST_APP}")"
  if [[ -n "${REMAINING}" ]]; then
    echo "LỖI: Phiên bản Hugo Open Key đang chạy tại ${DEST_APP} (PID: ${REMAINING}) chưa thể dừng an toàn — huỷ nâng cấp." >&2
    STOPPED_OLD_APP=0
    exit 1
  fi
fi

# 6. Transactional swap: preserve working backup until new bundle reaches status=active
if [[ "${HAD_OLD_BACKUP}" -eq 1 ]]; then
  echo "==> Giữ nguyên bản sao lưu phiên bản cũ chưa hoàn tất trước đó (v${OLD_SHORT_VER}) tại ${BACKUP_APP}..."
  rm -rf "${DEST_APP}"
elif [[ -d "${DEST_APP}" ]]; then
  if [[ "${HUGO_INSTALL_TEST_MODE:-0}" -eq 1 ]] && [[ "${HUGO_TEST_FAIL_STEP:-}" == "backup_mv" ]]; then
    echo "LỖI: Không thể đổi tên bản cũ sang bản sao lưu (mô phỏng lỗi backup_mv)." >&2
    exit 1
  fi
  if ! mv "${DEST_APP}" "${BACKUP_APP}"; then
    echo "LỖI: Không thể sao lưu phiên bản cũ tại ${DEST_APP}." >&2
    exit 1
  fi
  HAD_OLD_BACKUP=1
fi

if [[ "${HUGO_INSTALL_TEST_MODE:-0}" -eq 1 ]] && [[ "${HUGO_TEST_FAIL_STEP:-}" == "stage_mv" ]]; then
  echo "LỖI: Không thể chép phiên bản mới vào ${DEST_APP} (mô phỏng lỗi stage_mv) — tự động khôi phục bản cũ." >&2
  exit 1
fi
if ! mv "${STAGE_APP}" "${DEST_APP}"; then
  echo "LỖI: Không thể di chuyển gói mới vào ${DEST_APP} — tự động khôi phục phiên bản cũ." >&2
  exit 1
fi
STAGE_APP=""

DEST_REAL="$(cd "${DEST_APP}" && pwd -P)"
DEST_EXEC_REAL="${DEST_REAL}/Contents/MacOS/HugoOpenKey"

if [[ "${HAD_OLD_BACKUP}" -eq 1 ]]; then
  (
    umask 077
    printf 'dest_bundle=%s\nold_short_version=%s\nold_bundle_version=%s\nnew_short_version=%s\nnew_bundle_version=%s\nwas_running=%s\n' \
      "${DEST_REAL}" "${OLD_SHORT_VER}" "${OLD_BUILD_VER}" "${EXPECTED_SHORT_VER}" "${EXPECTED_BUILD_VER}" "${WAS_RUNNING}" > "${BACKUP_META}"
  )
fi

if [[ "${SKIP_LAUNCH}" -eq 1 ]]; then
  if [[ "${HAD_OLD_BACKUP}" -eq 1 ]]; then
    PRESERVE_BACKUP_ON_EXIT=1
    echo "==> Đã đặt gói mới tại ${DEST_REAL} (SKIP_LAUNCH=1). Bản sao lưu v${OLD_SHORT_VER} vẫn được giữ tại ${BACKUP_APP} cho đến khi bộ gõ mới khởi tạo thành công."
  else
    SWAP_COMMITTED=1
    echo "==> Đã cài đặt gói mới tại ${DEST_REAL} v${EXPECTED_SHORT_VER} (SKIP_LAUNCH=1)."
  fi
  exit 0
fi

rm -f "${READY_STATE_FILE}" 2>/dev/null || true

LAUNCH_OK=0
if [[ -n "${HUGO_OPENKEY_READY_STATE_FILE:-}" ]]; then
  /usr/bin/open --env "HUGO_OPENKEY_READY_STATE_FILE=${READY_STATE_FILE}" -n "${DEST_APP}" && LAUNCH_OK=1 || LAUNCH_OK=0
else
  /usr/bin/open -n "${DEST_APP}" && LAUNCH_OK=1 || LAUNCH_OK=0
fi

if [[ "${LAUNCH_OK}" -ne 1 ]]; then
  echo "LỖI: Không thể mở phiên bản mới (${DEST_APP}) — tự động khôi phục phiên bản cũ." >&2
  exit 1
fi

VERIFIED_PID=""
IN_WAITING_PERMISSION=0
SAW_NEW_PROCESS=0
SAW_RELAUNCH=0
RELAUNCH_TICKS=0

for _tick in $(seq 1 "${STARTUP_TICKS}"); do
  sleep 0.2
  STATE_INFO="$(inspect_bundle_readiness "${DEST_REAL}" "${EXPECTED_SHORT_VER}" "${EXPECTED_BUILD_VER}")"
  CUR_STATE="${STATE_INFO%%:*}"
  CUR_PID="${STATE_INFO#*:}"

  if [[ "${CUR_STATE}" == "active" ]]; then
    sleep 0.4
    STATE_RECHECK="$(inspect_bundle_readiness "${DEST_REAL}" "${EXPECTED_SHORT_VER}" "${EXPECTED_BUILD_VER}")"
    if [[ "${STATE_RECHECK%%:*}" == "active" ]] && [[ "${STATE_RECHECK#*:}" == "${CUR_PID}" ]]; then
      VERIFIED_PID="${CUR_PID}"
      break
    fi
  elif [[ "${CUR_STATE}" == "init_failed" ]]; then
    echo "LỖI: Phiên bản mới (${EXPECTED_SHORT_VER}) khởi tạo bộ gõ thất bại (status=init_failed) — tự động khôi phục phiên bản cũ." >&2
    exit 1
  elif [[ "${CUR_STATE}" == "waiting_permission" ]]; then
    IN_WAITING_PERMISSION=1
    break
  elif [[ "${CUR_STATE}" == "relaunching_ax" ]] || [[ "${CUR_STATE}" == "relaunching_ax_handoff" ]]; then
    SAW_RELAUNCH=1
    RELAUNCH_TICKS=$((RELAUNCH_TICKS + 1))
    if [[ "${RELAUNCH_TICKS}" -gt "${RELAUNCH_MAX_TICKS}" ]]; then
      break
    fi
    continue
  fi

  LIVE_NEW_PIDS="$(list_bundle_pids "${DEST_APP}")"
  if [[ -n "${LIVE_NEW_PIDS}" ]]; then
    SAW_NEW_PROCESS=1
  elif [[ "${SAW_NEW_PROCESS}" -eq 1 ]] || [[ "${_tick}" -ge "${LAUNCH_GRACE_TICKS}" ]]; then
    sleep 0.4
    RETRY_INFO="$(inspect_bundle_readiness "${DEST_REAL}" "${EXPECTED_SHORT_VER}" "${EXPECTED_BUILD_VER}")"
    RETRY_STATE="${RETRY_INFO%%:*}"
    if [[ "${RETRY_STATE}" == "active" ]] || [[ "${RETRY_STATE}" == "waiting_permission" ]] || [[ "${RETRY_STATE}" == "relaunching_ax" ]] || [[ "${RETRY_STATE}" == "relaunching_ax_handoff" ]]; then
      continue
    fi
    if [[ -z "$(list_bundle_pids "${DEST_APP}")" ]]; then
      if [[ "${SAW_RELAUNCH}" -eq 1 ]]; then
        echo "LỖI: Phiên bản mới tại ${DEST_REAL} đã thoát sớm sau bước tự khởi động lại làm mới quyền Trợ năng trước khi bộ gõ hoạt động — tự động khôi phục phiên bản cũ." >&2
      else
        echo "LỖI: Phiên bản mới tại ${DEST_REAL} đã thoát sớm trước khi bộ gõ hoạt động — tự động khôi phục phiên bản cũ." >&2
      fi
      exit 1
    fi
  fi
done

if [[ -z "${VERIFIED_PID}" ]] && [[ "${IN_WAITING_PERMISSION}" -eq 1 ]]; then
  echo "==> Hugo Open Key v${EXPECTED_SHORT_VER} đang chờ bạn cấp quyền Trợ năng (Accessibility) trong System Settings..." >&2
  if [[ "${HAD_OLD_BACKUP}" -eq 1 ]]; then
    echo "==> Bản sao lưu phiên bản cũ (v${OLD_SHORT_VER}) vẫn đang được giữ an toàn tại ${BACKUP_APP} cho đến khi bộ gõ mới thực sự hoạt động." >&2
  fi

  PERM_RELAUNCH_TICKS=0
  for _ptick in $(seq 1 "${PERMISSION_WAIT_TICKS}"); do
    sleep 0.2
    STATE_INFO="$(inspect_bundle_readiness "${DEST_REAL}" "${EXPECTED_SHORT_VER}" "${EXPECTED_BUILD_VER}")"
    CUR_STATE="${STATE_INFO%%:*}"
    CUR_PID="${STATE_INFO#*:}"

    if [[ "${CUR_STATE}" == "active" ]]; then
      sleep 0.4
      STATE_RECHECK="$(inspect_bundle_readiness "${DEST_REAL}" "${EXPECTED_SHORT_VER}" "${EXPECTED_BUILD_VER}")"
      if [[ "${STATE_RECHECK%%:*}" == "active" ]] && [[ "${STATE_RECHECK#*:}" == "${CUR_PID}" ]]; then
        VERIFIED_PID="${CUR_PID}"
        break
      fi
    elif [[ "${CUR_STATE}" == "init_failed" ]]; then
      echo "LỖI: Phiên bản mới khởi tạo bộ gõ thất bại sau khi kiểm tra quyền (status=init_failed) — tự động khôi phục phiên bản cũ." >&2
      exit 1
    elif [[ "${CUR_STATE}" == "relaunching_ax" ]] || [[ "${CUR_STATE}" == "relaunching_ax_handoff" ]]; then
      PERM_RELAUNCH_TICKS=$((PERM_RELAUNCH_TICKS + 1))
      if [[ "${PERM_RELAUNCH_TICKS}" -le "${RELAUNCH_MAX_TICKS}" ]]; then
        continue
      fi
    fi

    if [[ -z "$(list_bundle_pids "${DEST_APP}")" ]]; then
      if [[ -d "${ROLLBACK_LOCK}" ]] || { [[ "${HAD_OLD_BACKUP}" -eq 1 ]] && [[ ! -d "${BACKUP_APP}" ]]; }; then
        SWAP_COMMITTED=1
        exit 0
      fi
      sleep 0.4
      if [[ -d "${ROLLBACK_LOCK}" ]] || { [[ "${HAD_OLD_BACKUP}" -eq 1 ]] && [[ ! -d "${BACKUP_APP}" ]]; }; then
        SWAP_COMMITTED=1
        exit 0
      fi
      RETRY_PERM_INFO="$(inspect_bundle_readiness "${DEST_REAL}" "${EXPECTED_SHORT_VER}" "${EXPECTED_BUILD_VER}")"
      RETRY_PERM_STATE="${RETRY_PERM_INFO%%:*}"
      if [[ "${RETRY_PERM_STATE}" == "active" ]] || [[ "${RETRY_PERM_STATE}" == "waiting_permission" ]] || [[ "${RETRY_PERM_STATE}" == "relaunching_ax" ]] || [[ "${RETRY_PERM_STATE}" == "relaunching_ax_handoff" ]]; then
        continue
      fi
      if [[ -z "$(list_bundle_pids "${DEST_APP}")" ]]; then
        echo "LỖI: Phiên bản mới đã đóng khi chưa kích hoạt bộ gõ — tự động khôi phục phiên bản cũ." >&2
        exit 1
      fi
    fi
  done

  if [[ -z "${VERIFIED_PID}" ]]; then
    if [[ "${HUGO_ROLLBACK_ON_PERMISSION_TIMEOUT:-0}" -eq 1 ]]; then
      echo "LỖI: Hết thời gian chờ cấp quyền Trợ năng — tự động khôi phục phiên bản cũ." >&2
      exit 1
    fi

    PRESERVE_BACKUP_ON_EXIT=1
    echo "CẢNH BÁO: Hugo Open Key v${EXPECTED_SHORT_VER} vẫn đang chờ cấp quyền Trợ năng (bộ gõ chưa hoạt động)." >&2
    if [[ "${HAD_OLD_BACKUP}" -eq 1 ]]; then
      echo "  • Bản sao lưu phiên bản cũ (v${OLD_SHORT_VER}) ĐƯỢC GIỮ NGUYÊN tại: ${BACKUP_APP}" >&2
      echo "  • Để khôi phục về phiên bản cũ bất cứ lúc nào: chọn '↩️ Khôi phục phiên bản cũ...' trên thanh Menu hoặc chạy:" >&2
      echo "      DEST_DIR=\"${DEST_DIR_REAL}\" bash scripts/install-macos.sh --rollback" >&2
      echo "  • Nếu bạn bật quyền Trợ năng thành công, bản sao lưu sẽ tự động được dọn sau khi bộ gõ hoạt động." >&2
    fi
    exit 75
  fi
fi

if [[ -z "${VERIFIED_PID}" ]]; then
  ALIVE_PIDS="$(list_bundle_pids "${DEST_APP}" | tr '\n' ' ' | sed 's/[[:space:]]*$//')"
  if [[ -n "${ALIVE_PIDS}" ]]; then
    echo "LỖI: Phiên bản mới tại ${DEST_REAL} (PID ${ALIVE_PIDS}) vẫn đang chạy nhưng chưa báo trạng thái bộ gõ sẵn sàng (ready-state) trong thời gian chờ — tự động khôi phục phiên bản cũ." >&2
  elif [[ "${SAW_RELAUNCH}" -eq 1 ]]; then
    echo "LỖI: Phiên bản mới (${EXPECTED_SHORT_VER}) đã thoát sớm sau bước tự khởi động lại làm mới quyền Trợ năng trước khi đạt trạng thái hoạt động — tự động khôi phục phiên bản cũ." >&2
  else
    echo "LỖI: Phiên bản mới (${EXPECTED_SHORT_VER} build ${EXPECTED_BUILD_VER}) tại ${DEST_REAL} không đạt trạng thái bộ gõ hoạt động (status=active) — tự động khôi phục phiên bản cũ." >&2
  fi
  exit 1
fi

SWAP_COMMITTED=1
rm -rf "${BACKUP_APP}" "${BACKUP_META}" 2>/dev/null || true
echo "==> Đã cài đặt & xác minh bộ gõ hoạt động thành công (status=active, PID ${VERIFIED_PID}): ${DEST_REAL} v${EXPECTED_SHORT_VER} (build ${EXPECTED_BUILD_VER}, kiến trúc: ${ARCHS})"
echo "==> Thiết lập & bảng gõ tắt cũ được giữ nguyên."
