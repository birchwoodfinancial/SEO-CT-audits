#!/usr/bin/env bash
# Install/configure the Profound extension for the Claude SEO plugin.
#
# STATUS: scaffold — checks prerequisites and explains what's needed; does not yet
# call the Profound API. Implement before using /seo profound.
set -euo pipefail

echo "Profound extension setup"
echo "==========================="
echo "Powers: /seo profound citations|prompts|competitors|alerts"
echo

if [ -z "${PROFOUND_API_KEY:-}" ]; then
  echo "PROFOUND_API_KEY is not set."
  echo "Get a key from your Profound account and export:"
  echo "  export PROFOUND_API_KEY=..."
  exit 1
fi

echo "PROFOUND_API_KEY is set."
echo "Next step (not yet automated here): implement the Profound API calls behind"
echo "/seo profound."
