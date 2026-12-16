#!/usr/bin/env bash
set -euo pipefail
[ "$EUID" -eq 0 ] || exec sudo "$0" "$@"
if [ "${1:-}" = "uninstall" ]; then
  rm -f /usr/local/bin/declarfed; rm -rf /usr/share/doc/declarfed
  echo "Removed (your /etc/declarfed config was kept)."; exit 0
fi
python3 -c 'import tomllib' 2>/dev/null || { echo "Python 3.11+ required"; exit 1; }
here="$(cd "$(dirname "$0")" && pwd)"
src=""
for f in declarfed declarfed.txt declarfed.py; do [ -f "$here/$f" ] && src="$here/$f" && break; done
[ -n "$src" ] || { echo "Can't find the 'declarfed' script in $here. Download it into the same folder as install.sh."; exit 1; }
install -Dm755 "$src" /usr/local/bin/declarfed
install -d /etc/declarfed /usr/share/doc/declarfed
[ -d "$here/example" ] && cp -r "$here/example" /usr/share/doc/declarfed/ || true
[ -f "$here/DOCS.md" ] && install -Dm644 "$here/DOCS.md" /usr/share/doc/declarfed/DOCS.md || true
[ -e /etc/declarfed/configuration.fed ] || declarfed init
echo "Installed. Edit /etc/declarfed/configuration.fed, then: declarfed plan && sudo declarfed apply"
