#!/usr/bin/env bash
# Install/configure the DataForSEO extension for the Claude SEO plugin.
#
# STATUS: scaffold — checks prerequisites and explains what's needed; does not yet
# register the DataForSEO MCP server. Wire that up before using /seo dataforseo.
set -euo pipefail

echo "DataForSEO extension setup"
echo "============================"
echo "Powers: /seo dataforseo serp|keywords|backlinks|onpage|... (23 data commands)"
echo

MISSING=0
if [ -z "${DATAFORSEO_LOGIN:-}" ]; then
  echo "DATAFORSEO_LOGIN is not set."
  MISSING=1
fi
if [ -z "${DATAFORSEO_PASSWORD:-}" ]; then
  echo "DATAFORSEO_PASSWORD is not set."
  MISSING=1
fi

if [ "$MISSING" = "1" ]; then
  echo
  echo "Create an account and API credentials at https://dataforseo.com/ and export:"
  echo "  export DATAFORSEO_LOGIN=..."
  echo "  export DATAFORSEO_PASSWORD=..."
  exit 1
fi

echo "DataForSEO credentials are set."
echo "Next step (not yet automated here): register the DataForSEO MCP server with"
echo "Claude Code so the /seo dataforseo command can call it. Use /seo dataforseo"
echo "costs config to set a spend threshold once it's wired up."
