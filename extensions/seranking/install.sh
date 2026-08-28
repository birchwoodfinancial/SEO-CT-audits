#!/usr/bin/env bash
# Install/configure the SE Ranking extension for the Claude SEO plugin.
#
# STATUS: scaffold — checks prerequisites and explains what's needed; does not yet
# call the SE Ranking API. Implement before using /seo seranking.
set -euo pipefail

echo "SE Ranking extension setup"
echo "============================="
echo "Powers: /seo seranking ai-visibility|serp|backlinks|competitors"
echo

if [ -z "${SERANKING_API_KEY:-}" ]; then
  echo "SERANKING_API_KEY is not set."
  echo "Get a key from your SE Ranking account and export:"
  echo "  export SERANKING_API_KEY=..."
  exit 1
fi

echo "SERANKING_API_KEY is set."
echo "Next step (not yet automated here): implement the SE Ranking API calls behind"
echo "/seo seranking."
