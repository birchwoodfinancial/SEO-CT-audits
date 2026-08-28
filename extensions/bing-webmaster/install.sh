#!/usr/bin/env bash
# Install/configure the Bing Webmaster Tools + IndexNow extension for the Claude SEO plugin.
#
# STATUS: scaffold — checks prerequisites and explains what's needed; does not yet
# wire up the API calls. Implement before using /seo bing.
set -euo pipefail

echo "Bing Webmaster extension setup"
echo "================================="
echo "Powers: /seo bing links|compare|submit|submit-batch|verify-indexnow"
echo

if [ -z "${BING_WEBMASTER_API_KEY:-}" ]; then
  echo "BING_WEBMASTER_API_KEY is not set."
  echo "Get a key from Bing Webmaster Tools (Settings > API Access) and export:"
  echo "  export BING_WEBMASTER_API_KEY=..."
fi

if [ -z "${INDEXNOW_KEY:-}" ]; then
  echo "INDEXNOW_KEY is not set (needed for /seo bing submit / submit-batch)."
  echo "Generate one at https://www.bing.com/indexnow, host <key>.txt at your site"
  echo "root, then export:"
  echo "  export INDEXNOW_KEY=..."
fi

if [ -z "${BING_WEBMASTER_API_KEY:-}" ] || [ -z "${INDEXNOW_KEY:-}" ]; then
  exit 1
fi

echo "Bing Webmaster credentials are set."
echo "Next step (not yet automated here): implement the Bing Webmaster API and"
echo "IndexNow HTTP calls behind /seo bing."
