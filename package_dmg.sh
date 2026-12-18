#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VERSION="${1:-1.0.0}"
APP_NAME="ChuDaiBiCorner"
APP_DIR="$ROOT_DIR/${APP_NAME}.app"
DIST_DIR="$ROOT_DIR/dist"
DMG_PATH="$DIST_DIR/${APP_NAME}-${VERSION}.dmg"
SHA_PATH="${DMG_PATH}.sha256"

# Ensure fresh Universal build
"$ROOT_DIR/build.sh"

mkdir -p "$DIST_DIR"
STAGE_DIR="$(mktemp -d "${TMPDIR:-/tmp}/${APP_NAME}_dmg_XXXXXX")"
trap 'rm -rf "$STAGE_DIR"' EXIT

cp -R "$APP_DIR" "$STAGE_DIR/${APP_NAME}.app"
ln -s /Applications "$STAGE_DIR/Applications"

cat > "$STAGE_DIR/HUONG_DAN_CAI_DAT.txt" <<'EOF'
☸ HƯỚNG DẪN CÀI ĐẶT CHUDAIBICORNER (macOS 13.0+ — Apple Silicon & Intel)

1. Kéo ứng dụng ChuDaiBiCorner.app thả vào thư mục Applications bên cạnh.
2. Mở ứng dụng từ Applications (hoặc Spotlight: ChuDaiBiCorner).
3. Nếu macOS hiển thị cảnh báo ứng dụng chưa công chứng (Gatekeeper) ở lần mở đầu tiên:
   - Mở Terminal và chạy:
       xattr -cr /Applications/ChuDaiBiCorner.app
   - Sau đó mở lại ChuDaiBiCorner bình thường.
4. Bấm biểu tượng ☸ trên thanh Menu Bar góc trên để chọn Kinh, Hình nền Phật, Font chữ, Màu quầng nền và kéo thanh trượt độ đậm nhạt / kích thước.
EOF

rm -f "$DMG_PATH" "$SHA_PATH"

echo "Creating compressed DMG installer: $DMG_PATH..."
/usr/bin/hdiutil create \
    -volname "$APP_NAME" \
    -srcfolder "$STAGE_DIR" \
    -ov \
    -format UDZO \
    -imagekey zlib-level=9 \
    "$DMG_PATH"

shasum -a 256 "$DMG_PATH" | awk '{print $1 "  " "ChuDaiBiCorner-'"$VERSION"'.dmg"}' > "$SHA_PATH"

echo "DMG created successfully:"
ls -lh "$DMG_PATH"
cat "$SHA_PATH"
