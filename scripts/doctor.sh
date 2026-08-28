#!/usr/bin/env bash
# Diagnose runtime, dependency, and Chromium readiness for the Claude SEO plugin.
# Read-only: never installs or modifies anything. Omits absolute paths and env values.
set -uo pipefail

PLUGIN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VENV_DIR="$PLUGIN_DIR/.seo-runtime/venv"
STATUS=0

check() {
  local label="$1" ok="$2"
  if [ "$ok" = "0" ]; then
    echo "[ok]   $label"
  else
    echo "[fail] $label"
    STATUS=1
  fi
}

command -v python3 >/dev/null 2>&1
check "python3 available" $?

[ -d "$VENV_DIR" ]
check "isolated runtime created (run /seo setup if missing)" $?

if [ -d "$VENV_DIR" ]; then
  # shellcheck disable=SC1091
  source "$VENV_DIR/bin/activate" 2>/dev/null

  python -c "import requests" 2>/dev/null
  check "requests installed" $?

  python -c "import bs4" 2>/dev/null
  check "beautifulsoup4 installed" $?

  python -c "import lxml" 2>/dev/null
  check "lxml installed" $?

  python -c "import playwright" 2>/dev/null
  check "playwright package installed" $?

  python -c "
from playwright.sync_api import sync_playwright
with sync_playwright() as p:
    b = p.chromium.launch()
    b.close()
" >/dev/null 2>&1
  check "playwright chromium launches" $?

  deactivate 2>/dev/null || true
fi

echo
if [ "$STATUS" = "0" ]; then
  echo "All checks passed."
else
  echo "Some checks failed. Run /seo setup to fix."
fi
exit $STATUS
