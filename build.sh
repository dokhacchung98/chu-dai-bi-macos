#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$ROOT_DIR/ChuDaiBiCorner.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RES_DIR="$CONTENTS_DIR/Resources"
FONTS_DIR="$RES_DIR/Fonts"
TEXTS_DIR="$RES_DIR/Texts"

mkdir -p "$ROOT_DIR/Fonts" "$ROOT_DIR/Assets" "$ROOT_DIR/Texts" "$MACOS_DIR" "$FONTS_DIR" "$TEXTS_DIR"

download_font() {
    local target="$1"
    local url="$2"
    if [ ! -f "$target" ]; then
        echo "Downloading $(basename "$target")..."
        curl -fL --retry 3 "$url" -o "$target"
    fi
}

# Download all 8 verified Unicode Vietnamese fonts if missing
download_font "$ROOT_DIR/Fonts/Charm-Bold.ttf" "https://raw.githubusercontent.com/google/fonts/main/ofl/charm/Charm-Bold.ttf"
download_font "$ROOT_DIR/Fonts/Spectral-SemiBold.ttf" "https://raw.githubusercontent.com/google/fonts/main/ofl/spectral/Spectral-SemiBold.ttf"
download_font "$ROOT_DIR/Fonts/LFHYHuaGuan.ttf" "https://raw.githubusercontent.com/lengnef/store/main/fonts/LF%20HYHuaGuan.ttf"
download_font "$ROOT_DIR/Fonts/Sriracha-Regular.ttf" "https://raw.githubusercontent.com/google/fonts/main/ofl/sriracha/Sriracha-Regular.ttf"
download_font "$ROOT_DIR/Fonts/Merienda.ttf" "https://raw.githubusercontent.com/google/fonts/main/ofl/merienda/Merienda%5Bwght%5D.ttf"
download_font "$ROOT_DIR/Fonts/ThuphapXuan.ttf" "https://raw.githubusercontent.com/fontsfree/thuphapthanhcong/main/ThuphapXuan.ttf"
download_font "$ROOT_DIR/Fonts/ThuPhapThanhCong.ttf" "https://raw.githubusercontent.com/fontsfree/thuphapthanhcong/main/THUPHAPTHANHCONG.TTF"
download_font "$ROOT_DIR/Fonts/LFNghichThuyHan.ttf" "https://raw.githubusercontent.com/lengnef/store/main/fonts/LF%20Nghich%20Thuy%20Han.ttf"

# Fetch & sanitize full sutra texts (Chú Lăng Nghiêm 5 Đệ & Kinh Địa Tạng 13 Phẩm) if missing
echo "Preparing full sutra texts..."
python3 "$ROOT_DIR/scripts/fetch_sutras.py"

# Generate custom golden Dharma Wheel AppIcon.icns
echo "Generating AppIcon.icns..."
swiftc -O "$ROOT_DIR/scripts/generate_icon.swift" -o "$ROOT_DIR/scripts/generate_icon"
"$ROOT_DIR/scripts/generate_icon" "$RES_DIR/AppIcon.icns"

# Compile & run Buddha artwork processor for all built-in backgrounds
echo "Processing faint golden Buddha backgrounds..."
swiftc -O "$ROOT_DIR/scripts/prepare_buddha.swift" -o "$ROOT_DIR/scripts/prepare_buddha"
"$ROOT_DIR/scripts/prepare_buddha" "$ROOT_DIR/Assets/buddha_raw.png" "$RES_DIR/buddha_shakyamuni.png"
cp "$RES_DIR/buddha_shakyamuni.png" "$RES_DIR/buddha.png"
"$ROOT_DIR/scripts/prepare_buddha" "$ROOT_DIR/Assets/buddha_adida_raw.png" "$RES_DIR/buddha_adida.png"
"$ROOT_DIR/scripts/prepare_buddha" "$ROOT_DIR/Assets/buddha_duocsu_raw.png" "$RES_DIR/buddha_duocsu.png"
"$ROOT_DIR/scripts/prepare_buddha" "$ROOT_DIR/Assets/buddha_dilac_raw.png" "$RES_DIR/buddha_dilac.png"
"$ROOT_DIR/scripts/prepare_buddha" "$ROOT_DIR/Assets/buddha_quanam_raw.png" "$RES_DIR/buddha_quanam.png"
"$ROOT_DIR/scripts/prepare_buddha" "$ROOT_DIR/Assets/buddha_daithechi_raw.png" "$RES_DIR/buddha_daithechi.png"
"$ROOT_DIR/scripts/prepare_buddha" "$ROOT_DIR/Assets/buddha_diatang_raw.png" "$RES_DIR/buddha_diatang.png"
"$ROOT_DIR/scripts/prepare_buddha" "$ROOT_DIR/Assets/buddha_vanthu_raw.png" "$RES_DIR/buddha_vanthu.png"
"$ROOT_DIR/scripts/prepare_buddha" "$ROOT_DIR/Assets/buddha_phohien_raw.png" "$RES_DIR/buddha_phohien.png"
"$ROOT_DIR/scripts/prepare_buddha" --lotus "$RES_DIR/buddha_lotus.png"

# Copy bundle metadata, fonts, and texts
cp "$ROOT_DIR/Info.plist" "$CONTENTS_DIR/Info.plist"
cp "$ROOT_DIR/Fonts/"*.ttf "$FONTS_DIR/"
cp "$ROOT_DIR/Texts/chu_lang_nghiem.txt" "$TEXTS_DIR/"
cp "$ROOT_DIR/Texts/kinh_dia_tang.txt" "$TEXTS_DIR/"

# Compile Universal macOS binary (arm64 + x86_64, macOS 13.0+)
SWIFT_SOURCES=(
    "$ROOT_DIR/Sources/ChuDaiBiText.swift"
    "$ROOT_DIR/Sources/AppSettings.swift"
    "$ROOT_DIR/Sources/SutraScrollView.swift"
    "$ROOT_DIR/Sources/SettingsWindowController.swift"
    "$ROOT_DIR/Sources/main.swift"
)

echo "Compiling ChuDaiBiCorner (arm64 + x86_64 Universal)..."
swiftc -O -target arm64-apple-macos13.0 \
    -framework AppKit \
    -framework QuartzCore \
    -framework CoreText \
    -framework UniformTypeIdentifiers \
    "${SWIFT_SOURCES[@]}" \
    -o "$MACOS_DIR/ChuDaiBiCorner_arm64"

swiftc -O -target x86_64-apple-macos13.0 \
    -framework AppKit \
    -framework QuartzCore \
    -framework CoreText \
    -framework UniformTypeIdentifiers \
    "${SWIFT_SOURCES[@]}" \
    -o "$MACOS_DIR/ChuDaiBiCorner_x86_64"

/usr/bin/lipo -create \
    -output "$MACOS_DIR/ChuDaiBiCorner" \
    "$MACOS_DIR/ChuDaiBiCorner_arm64" \
    "$MACOS_DIR/ChuDaiBiCorner_x86_64"
rm -f "$MACOS_DIR/ChuDaiBiCorner_arm64" "$MACOS_DIR/ChuDaiBiCorner_x86_64"

# Clean extended attributes & ad-hoc codesign
xattr -cr "$APP_DIR" >/dev/null 2>&1 || true
codesign --force --deep --sign - "$APP_DIR"

echo "Build complete (Universal arm64 + x86_64): $APP_DIR"
