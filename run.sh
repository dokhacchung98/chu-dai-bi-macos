#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$ROOT_DIR/ChuDaiBiCorner.app"

if [ ! -d "$APP_DIR" ]; then
    "$ROOT_DIR/build.sh"
fi

pkill -x ChuDaiBiCorner >/dev/null 2>&1 || true
sleep 0.3
/usr/bin/open "$APP_DIR"
echo "Launched ChuDaiBiCorner.app"
