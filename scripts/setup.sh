#!/usr/bin/env bash
# Create/refresh the isolated Python runtime + Playwright Chromium for the Claude SEO plugin.
# Never installs packages globally: everything lives under .seo-runtime/ inside the plugin.
set -euo pipefail

PLUGIN_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VENV_DIR="$PLUGIN_DIR/.seo-runtime/venv"

if ! command -v python3 >/dev/null 2>&1; then
  echo "python3 not found. Install Python 3.9+ and re-run /seo setup." >&2
  exit 1
fi

if [ ! -d "$VENV_DIR" ]; then
  echo "Creating isolated Python runtime..."
  python3 -m venv "$VENV_DIR"
fi

# shellcheck disable=SC1091
source "$VENV_DIR/bin/activate"

echo "Installing Python dependencies..."
pip install --quiet --upgrade pip
pip install --quiet -r "$PLUGIN_DIR/requirements.txt"

echo "Installing Playwright Chromium..."
python -m playwright install chromium

echo "Setup complete: Python runtime and Playwright Chromium are ready."
