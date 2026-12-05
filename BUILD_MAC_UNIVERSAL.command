#!/bin/bash
set -e
ROOT="$(cd "$(dirname "$0")" && pwd)"
export LIVECUT_UNIVERSAL=1
exec /bin/bash "$ROOT/Scripts/Build-Mac.sh"
