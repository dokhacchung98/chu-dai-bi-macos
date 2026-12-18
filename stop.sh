#!/usr/bin/env bash
set -euo pipefail
pkill -x ChuDaiBiCorner >/dev/null 2>&1 && echo "Stopped ChuDaiBiCorner" || echo "ChuDaiBiCorner is not running"
