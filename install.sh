#!/usr/bin/env bash
# Entry point: detects OS and runs the matching installer.
# Usage: clone this repo, cd into it, then run ./install.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

case "$(uname -s)" in
    Linux)  exec "$SCRIPT_DIR/install/linux.sh" ;;
    Darwin) exec "$SCRIPT_DIR/install/macos.sh" ;;
    *) echo "Unsupported OS: $(uname -s)" >&2; exit 1 ;;
esac
