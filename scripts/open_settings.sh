#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if ! pgrep -x ChuDaiBiCorner >/dev/null 2>&1; then
    "$ROOT_DIR/run.sh"
    sleep 0.8
fi

swift -e '
import Foundation
DistributedNotificationCenter.default().postNotificationName(
    Notification.Name("local.screenview.chudaibicorner.ipc"),
    object: "showSettings",
    userInfo: nil,
    deliverImmediately: true
)
'
