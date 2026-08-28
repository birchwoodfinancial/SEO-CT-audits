#!/usr/bin/env bash
# Install Unlighthouse for the Claude SEO plugin's /seo unlighthouse command.
# MIT-licensed, runs locally, no API key or quota required.
set -euo pipefail

if ! command -v node >/dev/null 2>&1; then
  echo "Node.js 18+ is required. Install it and re-run this script." >&2
  exit 1
fi

NODE_MAJOR="$(node -v | sed 's/^v//' | cut -d. -f1)"
if [ "$NODE_MAJOR" -lt 18 ]; then
  echo "Node.js 18+ is required (found $(node -v))." >&2
  exit 1
fi

EXT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$EXT_DIR"

echo "Installing unlighthouse..."
npm install --no-save unlighthouse

echo "Unlighthouse installed. Run it via: /seo unlighthouse <url>"
