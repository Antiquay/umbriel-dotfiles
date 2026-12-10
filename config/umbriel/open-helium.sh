#!/usr/bin/env bash
set -euo pipefail

if command -v helium >/dev/null; then
    exec helium "$@"
fi
exec helium-browser "$@"
