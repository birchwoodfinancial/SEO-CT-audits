#!/usr/bin/env bash
# Install/configure the Firecrawl extension for the Claude SEO plugin.
#
# STATUS: scaffold — this checks prerequisites and explains what's needed; it does not
# yet register the Firecrawl MCP server. Wire that up (e.g. via `claude mcp add`
# pointing at the Firecrawl MCP server, per Firecrawl's docs) before using
# /seo firecrawl.
set -euo pipefail

echo "Firecrawl extension setup"
echo "=========================="
echo "Powers: /seo firecrawl crawl|map|scrape|search"
echo

if [ -z "${FIRECRAWL_API_KEY:-}" ]; then
  echo "FIRECRAWL_API_KEY is not set."
  echo "Get a key at https://www.firecrawl.dev/ and export it:"
  echo "  export FIRECRAWL_API_KEY=fc-..."
  exit 1
fi

echo "FIRECRAWL_API_KEY is set."
echo "Next step (not yet automated here): register the Firecrawl MCP server with"
echo "Claude Code so the /seo firecrawl command can call it."
