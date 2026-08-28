#!/usr/bin/env bash
# Install/configure the Ahrefs extension for the Claude SEO plugin.
#
# STATUS: scaffold — checks prerequisites and explains what's needed; does not yet
# register the official Ahrefs MCP server. Wire that up before using /seo ahrefs.
set -euo pipefail

echo "Ahrefs extension setup"
echo "========================"
echo "Powers: /seo ahrefs metrics|backlinks|organic|content"
echo

if [ -z "${AHREFS_API_TOKEN:-}" ]; then
  echo "AHREFS_API_TOKEN is not set."
  echo "Generate a token in your Ahrefs account (requires an API-enabled plan) and export:"
  echo "  export AHREFS_API_TOKEN=..."
  exit 1
fi

echo "AHREFS_API_TOKEN is set."
echo "Next step (not yet automated here): register the official Ahrefs MCP server with"
echo "Claude Code so the /seo ahrefs command can call it."
