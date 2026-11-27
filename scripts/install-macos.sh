#!/usr/bin/env bash
set -euo pipefail

# ==============================================================================
# Hugo Open Key — Safe Transactional macOS Installer with Mandatory SHA-256,
# Bundle Integrity/Origin Check Before Re-Sign, Exact Path+Version Readiness
# Verification & Guaranteed Rollback
# ==============================================================================

REPO="${REPO:-iDMA-dev/Hugo-Open-Key}"
RELEASE_API_URL="${RELEASE_API_URL:-https://api.github.com/repos/${REPO}/releases/latest}"
APP_NAME="HugoOpenKey.app"
BUNDLE_ID="com.hugo.openkey"
MIN_FREE_KB="${MIN_FREE_KB:-61440}" # 60 MB minimum free disk space
SKIP_LAUNCH="${SKIP_LAUNCH:-0}"
READY_STATE_FILE="${HUGO_OPENKEY_READY_STATE_FILE:-${HOME}/Library/Application Support/HugoOpenKey/ready-state.txt}"

TMP_DIR="$(mktemp -d /tmp/hugo-openkey-install.XXXXXX)"
MOUNT_POINT="${TMP_DIR}/mnt"
STAGE_APP=""
BACKUP_APP=""
DEST_APP=""
DEST_REAL=""
WAS_RUNNING=0
STOPPED_OLD_APP=0
SWAP_COMMITTED=0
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

reopen_previous_bundle() {
  local app_path="$1"
  rm -f "${READY_STATE_FILE}" 2>/dev/null || true
  if [[ -n "${HUGO_OPENKEY_READY_STATE_FILE:-}" ]]; then
    /usr/bin/open --env "HUGO_OPENKEY_READY_STATE_FILE=${READY_STATE_FILE}" -n "${app_path}" 2>/dev/null || true
  else
    /usr/bin/open "${app_path}" 2>/dev/null || true
  fi
  for _ in $(seq 1 15); do
    [[ -n "$(list_bundle_pids "${app_path}")" ]] && break
    sleep 0.15
  done
}

rollback_if_needed() {
  if [[ "${SWAP_COMMITTED}" -eq 0 ]]; then
    if [[ -n "${STAGE_APP}" ]] && [[ -e "${STAGE_APP}" ]]; then
      rm -rf "${STAGE_APP}" 2>/dev/null || true
    fi
    if [[ -n "${BACKUP_APP}" ]] && [[ -d "${BACKUP_APP}" ]]; then
      echo "==> Đang khôi phục phiên bản cũ từ bản sao lưu an toàn..." >&2
      if [[ -n "${DEST_APP}" ]] && [[ -d "${DEST_APP}" ]]; then
        for p in $(list_bundle_pids "${DEST_APP}"); do
          kill -TERM "${p}" 2>/dev/null || true
        done
        rm -rf "${DEST_APP}" 2>/dev/null || true
      fi
      mv "${BACKUP_APP}" "${DEST_APP}"
      if [[ "${WAS_RUNNING}" -eq 1 ]] && [[ "${SKIP_LAUNCH}" -eq 0 ]]; then
        echo "==> Mở lại phiên bản cũ để khôi phục bộ gõ..." >&2
        reopen_previous_bundle "${DEST_APP}"
      fi
    elif [[ "${STOPPED_OLD_APP}" -eq 1 ]] && [[ -n "${DEST_APP}" ]] && [[ -d "${DEST_APP}" ]]; then
      if [[ "${WAS_RUNNING}" -eq 1 ]] && [[ "${SKIP_LAUNCH}" -eq 0 ]]; then
        echo "==> Mở lại phiên bản cũ sau khi thao tác nâng cấp bị gián đoạn..." >&2
        reopen_previous_bundle "${DEST_APP}"
      fi
    fi
  fi
}

cleanup() {
  rollback_if_needed
  if [[ -d "${MOUNT_POINT}" ]]; then
    hdiutil detach "${MOUNT_POINT}" -quiet 2>/dev/null || true
  fi
  rm -rf "${TMP_DIR}" 2>/dev/null || true
}
trap cleanup EXIT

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

# 1. Resolve destination directory and check write permission + free disk space BEFORE touching running app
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

FREE_KB="$(df -Pk "${DEST_DIR}" | awk 'NR==2 {print $4}')"
if [[ -n "${FREE_KB}" ]] && [[ "${FREE_KB}" -lt "${MIN_FREE_KB}" ]]; then
  echo "LỖI: Không đủ dung lượng trống tại ${DEST_DIR} (còn ${FREE_KB} KB, cần tối thiểu ${MIN_FREE_KB} KB)." >&2
  exit 1
fi

DEST_DIR_REAL="$(cd "${DEST_DIR}" && pwd -P)"
DEST_APP="${DEST_DIR_REAL}/${APP_NAME}"
STAGE_APP="${DEST_DIR_REAL}/.HugoOpenKey.stage.$$.app"
BACKUP_APP="${DEST_DIR_REAL}/.HugoOpenKey.backup.$$.app"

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
  API_JSON="$(curl -fsSL --connect-timeout 8 --max-time 20 "${RELEASE_API_URL}")"
  DMG_URL="$(echo "${API_JSON}" | grep -Eo '(https|file)://[^"]+macOS-Universal\.dmg' | head -n 1 || true)"
  SHA_URL="$(echo "${API_JSON}" | grep -Eo '(https|file)://[^"]+SHA256SUMS\.txt' | head -n 1 || true)"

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
  curl -fSL --connect-timeout 8 --max-time 180 "${DMG_URL}" -o "${DMG_FILE}"

  echo "==> Đang tải và xác minh bắt buộc SHA-256 từ: ${SHA_URL}"
  curl -fsSL --connect-timeout 8 --max-time 20 "${SHA_URL}" -o "${TMP_DIR}/SHA256SUMS.txt"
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

rm -rf "${STAGE_APP}" "${BACKUP_APP}"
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

# Verify incoming bundle signature & identifier integrity FIRST (before any Keychain re-signing!)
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
if printf '%s\n' "${CS_DETAILS}" | grep -q '^Authority=' && ! printf '%s\n' "${CS_DETAILS}" | grep -q '^Signature=adhoc'; then
  ORIGIN_VERIFIED=1
fi

PERSISTENT_SHA1="$(/usr/bin/security find-identity -v -p codesigning 2>/dev/null | grep '"Hugo Open Key Code Signing"' | awk '{print $2}' | head -n 1 || true)"
if [[ -n "${PERSISTENT_SHA1}" ]]; then
  if [[ "${ORIGIN_VERIFIED}" -eq 1 ]]; then
    echo "==> Gói đã xác minh toàn vẹn & nguồn gốc — ký lại bằng chứng chỉ Keychain 'Hugo Open Key Code Signing' để giữ quyền Trợ năng..."
    codesign --force --deep --sign "${PERSISTENT_SHA1}" "${STAGE_APP}"
    codesign --verify --deep --strict "${STAGE_APP}"
  else
    echo "==> Bỏ qua tự động ký Keychain vì gói DMG cục bộ chưa kèm tệp SHA256SUMS.txt xác minh nguồn gốc."
  fi
fi

# 4. Stop ONLY the existing HugoOpenKey instance at DEST_APP and verify it actually exited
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
    echo "LỖI: Phiên bản Hugo Open Key đang chạy (PID: ${REMAINING}) chưa thể dừng an toàn — huỷ nâng cấp." >&2
    STOPPED_OLD_APP=0
    exit 1
  fi
fi

# 5. Transactional swap with fault-tolerant rollback & exact bundle+version readiness verification
if [[ -d "${DEST_APP}" ]]; then
  if [[ "${HUGO_INSTALL_TEST_MODE:-0}" -eq 1 ]] && [[ "${HUGO_TEST_FAIL_STEP:-}" == "backup_mv" ]]; then
    echo "LỖI: Không thể đổi tên bản cũ sang bản sao lưu (mô phỏng lỗi backup_mv)." >&2
    exit 1
  fi
  if ! mv "${DEST_APP}" "${BACKUP_APP}"; then
    echo "LỖI: Không thể sao lưu phiên bản cũ tại ${DEST_APP} — đang mở lại phiên bản cũ." >&2
    exit 1
  fi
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

if [[ "${SKIP_LAUNCH}" -eq 0 ]]; then
  rm -f "${READY_STATE_FILE}" 2>/dev/null || true

  if [[ -n "${HUGO_OPENKEY_READY_STATE_FILE:-}" ]]; then
    LAUNCH_OK=0
    /usr/bin/open --env "HUGO_OPENKEY_READY_STATE_FILE=${READY_STATE_FILE}" -n "${DEST_APP}" && LAUNCH_OK=1 || LAUNCH_OK=0
  else
    LAUNCH_OK=0
    /usr/bin/open -n "${DEST_APP}" && LAUNCH_OK=1 || LAUNCH_OK=0
  fi

  if [[ "${LAUNCH_OK}" -ne 1 ]]; then
    echo "LỖI: Không thể mở phiên bản mới (${DEST_APP}) — tự động khôi phục phiên bản cũ." >&2
    exit 1
  fi

  VERIFIED_PID=""
  for _ in $(seq 1 30); do
    sleep 0.2
    if [[ -f "${READY_STATE_FILE}" ]]; then
      R_PID="$(sed -n 's/^pid=//p' "${READY_STATE_FILE}" | head -n 1)"
      R_PATH="$(sed -n 's/^bundle_path=//p' "${READY_STATE_FILE}" | head -n 1)"
      R_SHORT="$(sed -n 's/^short_version=//p' "${READY_STATE_FILE}" | head -n 1)"
      R_BUILD="$(sed -n 's/^bundle_version=//p' "${READY_STATE_FILE}" | head -n 1)"
      if [[ "${R_PID}" =~ ^[0-9]+$ ]] && \
         [[ "${R_PATH}" == "${DEST_REAL}" ]] && \
         [[ "${R_SHORT}" == "${EXPECTED_SHORT_VER}" ]] && \
         [[ "${R_BUILD}" == "${EXPECTED_BUILD_VER}" ]] && \
         kill -0 "${R_PID}" 2>/dev/null; then
        PROC_COMM="$(/bin/ps -ww -p "${R_PID}" -o comm= 2>/dev/null || true)"
        if [[ "${PROC_COMM}" == "${DEST_EXEC_REAL}" ]]; then
          sleep 0.4
          if kill -0 "${R_PID}" 2>/dev/null && [[ -f "${READY_STATE_FILE}" ]]; then
            VERIFIED_PID="${R_PID}"
            break
          fi
        fi
      fi
    fi
  done

  if [[ -z "${VERIFIED_PID}" ]]; then
    echo "LỖI: Phiên bản mới (${EXPECTED_SHORT_VER} build ${EXPECTED_BUILD_VER}) tại ${DEST_REAL} không hoàn tất khởi động sẵn sàng — tự động khôi phục phiên bản cũ." >&2
    exit 1
  fi
fi

SWAP_COMMITTED=1
rm -rf "${BACKUP_APP}" 2>/dev/null || true
echo "==> Đã cài đặt & xác minh khởi chạy thành công: ${DEST_REAL} v${EXPECTED_SHORT_VER} (build ${EXPECTED_BUILD_VER}, kiến trúc: ${ARCHS})"
echo "==> Thiết lập & bảng gõ tắt cũ được giữ nguyên. Hãy bật quyền Trợ năng nếu macOS yêu cầu."
