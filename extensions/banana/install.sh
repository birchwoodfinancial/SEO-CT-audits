#!/usr/bin/env bash
# Install/configure the Banana (nanobanana-mcp / Gemini image generation) extension
# for the Claude SEO plugin.
#
# STATUS: scaffold — checks prerequisites and explains what's needed; does not yet
# register the nanobanana-mcp server. Wire that up before using /seo image-gen.
set -euo pipefail

echo "Banana (Gemini image generation) extension setup"
echo "===================================================="
echo "Powers: /seo image-gen og|hero|product|infographic|custom|batch"
echo

if [ -z "${GEMINI_API_KEY:-}" ]; then
  echo "GEMINI_API_KEY is not set."
  echo "Get a key from https://aistudio.google.com/apikey and export:"
  echo "  export GEMINI_API_KEY=..."
  exit 1
fi

echo "GEMINI_API_KEY is set."
echo "Next step (not yet automated here): install/register nanobanana-mcp so the"
echo "/seo image-gen command can call the Gemini image API through it."
