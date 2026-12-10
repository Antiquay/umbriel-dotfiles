#!/usr/bin/env bash
set -euo pipefail

repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
case ${1:-} in
    '') bash "$repo/install-packages.sh" ;;
    --configs-only) ;;
    --list) exec bash "$repo/install-packages.sh" --list ;;
    *) printf 'Usage: %s [--configs-only|--list]\n' "$0" >&2; exit 2 ;;
esac
exec bash "$repo/install-configs.sh"
