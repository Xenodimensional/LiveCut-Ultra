#!/bin/bash
set -e
ROOT="$(cd "$(dirname "$0")" && pwd)"
# Optional argument "universal" builds arm64 + x86_64 (same as BUILD_MAC_UNIVERSAL.command).
if [ "${1:-}" = "universal" ]; then export LIVECUT_UNIVERSAL=1; fi
exec /bin/bash "$ROOT/Scripts/Build-Mac.sh"
