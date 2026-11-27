#!/usr/bin/env bash
set -euo pipefail

REPO="iDMA-dev/Hugo-Open-Key"
APP_NAME="HugoOpenKey.app"
TMP_DIR="$(mktemp -d /tmp/hugo-openkey-install.XXXXXX)"
MOUNT_POINT=""
cleanup() {
  if [[ -n "${MOUNT_POINT}" ]] && [[ -d "${MOUNT_POINT}" ]]; then
    hdiutil detach "${MOUNT_POINT}" -quiet 2>/dev/null || true
  fi
  rm -rf "${TMP_DIR}"
}
trap cleanup EXIT

echo "==> Đang kiểm tra phiên bản Hugo Open Key mới nhất từ GitHub..."
API_JSON="$(curl -fsSL "https://api.github.com/repos/${REPO}/releases/latest")"
DMG_URL="$(echo "${API_JSON}" | grep -Eo 'https://[^"]+macOS-Universal\.dmg' | head -n 1 || true)"

if [[ -z "${DMG_URL}" ]]; then
  echo "Không tìm thấy gói macOS-Universal.dmg trong release mới nhất."
  exit 1
fi

echo "==> Đang tải: ${DMG_URL}"
curl -fSL "${DMG_URL}" -o "${TMP_DIR}/HugoOpenKey.dmg"

MOUNT_OUT="$(hdiutil attach -nobrowse -readonly "${TMP_DIR}/HugoOpenKey.dmg" | grep "/Volumes/" | tail -n 1)"
MOUNT_POINT="$(echo "${MOUNT_OUT}" | awk -F'\t' '{print $NF}')"
SRC_APP="${MOUNT_POINT}/${APP_NAME}"

if [[ ! -d "${SRC_APP}" ]]; then
  echo "Không tìm thấy ${APP_NAME} trong gói .dmg tải về."
  exit 1
fi

DEST_DIR="/Applications"
if [[ ! -w "${DEST_DIR}" ]]; then
  DEST_DIR="${HOME}/Applications"
  mkdir -p "${DEST_DIR}"
fi
DEST_APP="${DEST_DIR}/${APP_NAME}"

pkill -x HugoOpenKey 2>/dev/null || true
rm -rf "${DEST_APP}"
ditto "${SRC_APP}" "${DEST_APP}"
hdiutil detach "${MOUNT_POINT}" -quiet 2>/dev/null || true
MOUNT_POINT=""

xattr -cr "${DEST_APP}"

PERSISTENT_SHA1="$(/usr/bin/security find-identity -v -p codesigning 2>/dev/null | grep '"Hugo Open Key Code Signing"' | awk '{print $2}' | head -n 1 || true)"
if [[ -n "${PERSISTENT_SHA1}" ]]; then
  echo "==> Phát hiện chứng chỉ cố định 'Hugo Open Key Code Signing' — tự động ký lại để giữ nguyên quyền Trợ năng..."
  codesign --force --deep --sign "${PERSISTENT_SHA1}" "${DEST_APP}"
fi

codesign --verify --deep --strict "${DEST_APP}"

echo "==> Đã cài đặt thành công tại: ${DEST_APP}"
open "${DEST_APP}"
echo "==> Hãy bật quyền Trợ năng (Accessibility) cho Hugo Open Key nếu được yêu cầu."
