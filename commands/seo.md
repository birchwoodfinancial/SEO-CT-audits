---
description: Claude SEO — full-site audits, technical SEO, content E-E-A-T, schema, GEO, local, backlinks, and more.
argument-hint: <subcommand> [args]
allowed-tools: Read, Write, Edit, Bash, WebFetch, Agent, Glob, Grep
---

# /seo dispatcher

`$ARGUMENTS` is the full text after `/seo`. Parse the first word as the subcommand and
the rest as its arguments, then follow the matching section below. The full behavioral
spec (examples, output shapes, flags) for every subcommand lives in
`${CLAUDE_PLUGIN_ROOT}/docs/COMMANDS.md` — read it whenever a subcommand's exact
expected output isn't obvious from this file. Specialist subagents live in
`${CLAUDE_PLUGIN_ROOT}/agents/`; the crawler and runtime scripts live in
`${CLAUDE_PLUGIN_ROOT}/scripts/`. The synthesis methodology every `audit` and `page`
run follows — and the minimum bar every other recommendation must clear — is in
`${CLAUDE_PLUGIN_ROOT}/docs/AUDIT-FRAMEWORK.md` (the 10-principle PERCEIVE → ANALYZE →
VALIDATE → ACT framework). Read it before running `audit` or `page`.

If `$ARGUMENTS` is empty or the subcommand is unrecognized, print the Quick Reference
table from `docs/COMMANDS.md` and stop.

## Runtime commands

### `setup`
Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/setup.sh"`. This creates an isolated venv
under `.seo-runtime/` inside the plugin directory (never global) with the Python
dependencies from `requirements.txt`, and installs Playwright Chromium. Report the
script's output; if it fails, surface the exact error rather than guessing a fix.

### `doctor`
Run `bash "${CLAUDE_PLUGIN_ROOT}/scripts/doctor.sh"`. It is read-only — it never
installs or changes anything. Report each check's pass/fail. If anything failed, tell
the user to run `/seo setup`.

## Core audit commands (implemented via scripts/crawl.py + agents/)

`audit` and `page` run the full PERCEIVE → ANALYZE → VALIDATE → ACT loop below. Every
other single-purpose command in this file (`technical`, `content`, `schema`,
`images`, etc.) may skip the full loop, but each recommendation it emits still needs
to pass at least THINK (does it rest on a sound, named first principle) and ACCEPT
(is there a falsifiability line) before being reported — see
`docs/AUDIT-FRAMEWORK.md`.

### `audit <url>`

Walk through all four phases of `docs/AUDIT-FRAMEWORK.md` — don't jump straight from
raw findings to a priority list.

**PERCEIVE (observe external, observe internal, listen)**
1. Run the crawler: `"${CLAUDE_PLUGIN_ROOT}/.seo-runtime/venv/bin/python"
   "${CLAUDE_PLUGIN_ROOT}/scripts/crawl.py" <url> --max-pages 500 --out
   /tmp/seo-crawl.json` (fall back to plain `python3` if the venv doesn't exist yet —
   but recommend `/seo setup` first for Playwright-dependent checks). This is the
   "observe external" pass — just collect; do not score or classify yet. The
   framework also calls for SERP visibility, backlink/mention landscape, CrUX field
   data, and AI-citation patterns — pull those in via `/seo dataforseo`, `/seo
   backlinks`, `/seo google crux`, and `/seo geo` respectively when those data
   sources are configured, and say plainly when a signal is unavailable rather than
   silently skipping it.
2. From the homepage and a handful of crawled pages, infer the business type
   (e-commerce: product/cart/pricing pages and `Product` schema; SaaS: pricing tiers,
   "free trial"/"sign up" CTAs; local/brick-and-mortar or service-area business: NAP,
   address, map embed, `LocalBusiness` schema; publisher: blog/article-heavy with
   bylines and dates; multi-locale: hreflang tags present; programmatic: repeating URL
   template patterns like `/[city]/[service]`). A site can match more than one. As
   you do this, name the assumption each classification rests on (e.g. "assuming the
   homepage is representative") — this is the "observe internal" check; surface any
   assumption a reader would want the chance to reject.
3. Before recommending changes to a page's copy or structure, read what's actually
   there — the existing voice is data, not a blank slate to overwrite.

**ANALYZE (think, connect laterally, connect as a system)**
4. Always launch these 8 specialists (via the Agent tool, in parallel, passing each
   the crawl JSON): `seo-technical-auditor`, `seo-onpage-auditor`,
   `seo-content-eeat-auditor`, `seo-schema-auditor`, `seo-images-auditor`,
   `seo-core-web-vitals-auditor`, `seo-security-auditor`, `seo-mobile-auditor`.
5. Launch the conditional specialists whose trigger matched in step 2 (up to 7):
   `seo-ecommerce-auditor`, `seo-local-auditor`, `seo-hreflang-auditor`,
   `seo-programmatic-auditor`, `seo-backlinks-auditor`, `seo-geo-auditor`,
   `seo-sxo-auditor`.
6. Before bucketing by severity, identify the single highest-leverage constraint
   (often one technical defect — non-indexable, broken canonical, slow LCP — that
   gates everything downstream) and put it first regardless of how it scores.
   Then look across specialists for findings that reinforce or explain each other
   (e.g. a technical JS-rendering finding that's the upstream cause of a content
   finding) and merge those into one recommendation rather than reporting them
   twice. Any finding that doesn't connect to anything else is worth a second look —
   it may be a symptom, not a cause.
7. Sequence the merged recommendations into a dependency order: what unblocks the
   most other work goes first, what can be parallelized should be marked as such,
   and anything blocked on a missing tool/credential (an unconfigured extension) is
   flagged as a gap rather than silently dropped.

**VALIDATE (feel, accept)**
8. Pressure-test each recommendation against user experience, the site's existing
   brand voice, and realistic operator capacity (don't recommend 30 new pages to a
   two-person team) before it's allowed into the final plan.
9. Give each recommendation a falsifiability line — what would show it worked or
   failed — and retract or pivot anything rebuilt on a stale or contradicted
   assumption instead of doubling down on it.

**ACT (create, grow)**
10. If Playwright is available (per `/seo doctor`), capture homepage + a few
    key-page screenshots into `screenshots/`.
11. Compute an SEO Health Score (0-100): start at 100, subtract per finding by
    severity (CRITICAL -8, HIGH -4, MEDIUM -2, LOW -0.5), floor at 0, and show the
    category breakdown alongside the total. This bucketing happens after
    validation, not instead of it.
12. Write `FULL-AUDIT-REPORT.md` (all findings grouped by specialist, with severity
    and URL) and `ACTION-PLAN.md` (the validated, deduplicated, dependency-ordered
    recommendations, CRITICAL first).
13. Close the loop: suggest `/seo drift baseline <url>` to capture a comparison
    point, name one or two leading indicators worth monitoring, propose a re-audit
    cadence matched to the site's velocity, and name what this audit could not
    measure (offline conversion, brand lift, interviews) so the human can close
    those loops. End the report with what the next audit should look for.

Escalate to the user rather than deciding silently when: a recommendation rests on
an assumption you'd rather not own, validation surfaced a brand-voice/operator/hard
constraint you can see but not resolve, or the audit found no upstream constraint
and would otherwise recommend an optimization that may be premature.

### `page <url>`
Fetch the single page (WebFetch, or run `crawl.py <url> --max-pages 1` for full
extraction), then launch `seo-onpage-auditor`, `seo-content-eeat-auditor`,
`seo-technical-auditor`, `seo-schema-auditor`, `seo-images-auditor`, and
`seo-core-web-vitals-auditor` against just that page. Run the same four phases as
`audit` (`docs/AUDIT-FRAMEWORK.md`) at page scope — merge/connect the specialists'
findings, validate against UX/voice/capacity, then emit. Combine the result into one
Markdown report printed to the conversation (no file write unless asked), closing
with a falsifiability line per recommendation and one thing worth re-checking next
time.

### `technical <url>`
Run the crawler, then launch only `seo-technical-auditor`. Its 9 categories match
`docs/COMMANDS.md` exactly (crawlability, indexability, security, URL structure,
mobile, CWV, structured data, JS rendering, IndexNow).

### `content <url>`
Fetch the page/section, then launch only `seo-content-eeat-auditor`.

### `content-brief <topic or url>`
No crawl needed for a bare topic. Produce: primary + secondary target keywords,
search intent and audience, a section-by-section H2/H3 outline, internal link
targets (ask the user for their site if not already crawled), and competitor angles
to beat (reason from general SEO knowledge; use `/seo dataforseo serp` or `/seo
google keywords` for live data if those extensions are configured).

### `schema <url>`
Run the crawler (or WebFetch for a single URL), then launch only
`seo-schema-auditor`.

### `images <url>` / `images serp <keyword>` / `images optimize <path>`
- Bare `<url>`: crawl, then launch `seo-images-auditor`.
- `serp <keyword>`: requires live image-SERP data — check for the DataForSEO or SE
  Ranking extensions; if neither is configured, say so and point at `/seo
  dataforseo setup`.
- `optimize <path>`: read the local image file, report its size/format/dimensions,
  recommend WebP/AVIF conversion and compression targets, and draft an IPTC-style AI
  label (subject, description, keywords) for the file. Requires local file access,
  not a crawl.

### `sitemap <url>` / `sitemap generate`
- `<url>` (an `.xml` sitemap URL): fetch it, parse the XML, and validate: well-formed
  XML, ≤50,000 URLs (and ≤50MB uncompressed) per file, sample-check URL status codes,
  spot-check `lastmod` plausibility, flag deprecated `priority`/`changefreq` tags, and
  compare its URL set against a fresh crawl (`crawl.py`) to report coverage gaps in
  both directions.
- `generate`: ask (or infer from a prior `/seo audit`) the business type, walk through
  structure planning interactively, apply quality gates (cap location pages at 30, or
  50 for larger multi-region businesses — ask before exceeding), then emit valid
  sitemap XML plus a short doc explaining the structure.

## Strategy & content-architecture commands

### `plan <saas|local|ecommerce|publisher|agency>`
Produce a complete SEO strategy for the given business type: competitive analysis
approach, content calendar skeleton, a 4-phase implementation roadmap, and a proposed
site architecture. This is planning output (Markdown), not a live audit.

### `competitor-pages <url|generate>`
Generate comparison-page layouts ("X vs Y", "Alternatives to X"), feature comparison
matrices with scoring, and `Product`/`AggregateRating` JSON-LD. Apply fairness
guidelines: only include claims you can source, cite them, and never fabricate
competitor data or scores.

### `hreflang [<url>|audit <directory-or-url>]`
- Bare `<url>`: crawl, then launch `seo-hreflang-auditor`.
- `audit <directory>`: read the local build directory's HTML files directly (Glob for
  `*.html`) instead of crawling, extract hreflang/canonical tags per file, then run
  the same reciprocity/x-default/ISO-code checks.
Also supports generating correct hreflang `<link>` tags and sitemap XML on request.

### `programmatic [<url>|plan]`
- `<url>`: crawl the template family, then launch `seo-programmatic-auditor`.
- `plan`: design the template engine, URL pattern, internal linking approach
  (hub/spoke), and quality gates (minimum word count / uniqueness threshold, noindex
  rules for thin or faceted variants) before anything is built.

### `cluster [plan|execute|map] <seed-keyword>`
Bare `<seed>` = `plan <seed>`. Keyword-expand the seed into 50-200 candidates, group
by SERP overlap into semantic clusters (requires live SERP data — DataForSEO or SE
Ranking extension; without one, say so and offer a best-effort manual grouping
instead), classify intent per cluster, propose hub-and-spoke architecture and an
internal link matrix, and generate `cluster-map.html`. `plan --from strategy` reads a
prior `/seo plan` output instead of starting from a bare seed. `execute` turns
accepted clusters into content briefs (or delegates to a `claude-blog` skill/plugin if
one is installed). `map` regenerates the visualization from existing cluster data.

## Local & maps commands

### `local <url>`
Crawl, then launch `seo-local-auditor`.

### `maps <business> <location>` / `maps grid|gbp|reviews|competitors|nap|schema ...`
These require live Maps/GBP data sources this scaffold doesn't yet integrate (Google
Business Profile API, geo-grid rank tracking, review-platform aggregation). Say so
plainly, and offer to audit what's crawlable from the business's own website via
`seo-local-auditor` in the meantime.

## Backlinks

### `backlinks <url>` / `gap` / `toxic` / `new` / `verify` / `setup`
- `<url>`, `verify ... --links <file>`: launch `seo-backlinks-auditor` (free tier
  only in this scaffold).
- `gap`, `toxic`, `new`: these need a paid tier (DataForSEO) or signup tier (Moz/Bing
  Webmaster) — check whether the relevant extension is configured; if not, explain
  what's missing rather than fabricating authority/DA/PA numbers.
- `setup`: walk the user through the 3-tier cascade — point at Moz/Bing Webmaster
  Tools signup for tier 2, and `extensions/dataforseo/install.sh` for tier 3.

## SXO & drift

### `sxo <url> [keyword]` / `sxo wireframe <url>` / `sxo personas <url>`
Crawl the page, then launch `seo-sxo-auditor` with the keyword (for SERP-intent
comparison) when given, or in `personas`-only mode (skip SERP comparison) when asked.
`wireframe` asks the specialist to produce an IST (current-state) vs. SOLL
(target-state) wireframe description instead of a scored report.

### `drift baseline|compare|history <url>`
Not yet implemented with persistent storage in this scaffold (the spec calls for a
SQLite-backed baseline store with 17 severity-classified comparison rules over title,
meta description, canonical, hreflang, Open Graph, schema, headings, internal links,
robots, sitemap entry, indexability, Core Web Vitals, response status, and redirect
chain). For now: `baseline` can crawl the page and save the extracted JSON to
`.seo-runtime/drift/<url-hash>.json`; `compare` re-crawls and diffs field-by-field
against the saved baseline, reporting each change's severity by the same rule set;
`history` lists saved baselines for the URL. Building the full SQLite store and rule
engine is a good next increment — flag this to the user if they ask for it.

## E-commerce

### `ecommerce <url>` / `products <keyword>` / `gaps <domain>` / `schema <url>`
- `<url>`, `schema <url>`: crawl, then launch `seo-ecommerce-auditor`.
- `products`, `gaps`: need Google Shopping / marketplace visibility data (DataForSEO
  or a Shopping-specific API) not yet wired up — say so rather than guessing.

## FLOW framework

### `flow <find|leverage|optimize|win|local> [url|topic]` / `flow prompts` / `flow sync`
This scaffold does not yet bundle the 41 FLOW prompts (CC BY 4.0) themselves. `flow
prompts` should say they aren't bundled yet and point to the FLOW source; `flow sync`
would fetch/update them once bundled. For the staged commands, reason through the
Find/Leverage/Optimize/Win/Local stage using whatever evidence source is available
(a fresh crawl, GSC/GA4 via `/seo google` if configured, or the user's own input) and
be explicit about which evidence backs each recommendation.

## Google APIs

### `google setup|quotas|report ...|pagespeed|crux|crux-history|gsc|inspect|...`
Full behavior is in `docs/COMMANDS.md` under "Google SEO APIs" (4-tier credential
system: Tier 0 API-key-only for PSI/CrUX, Tier 1 OAuth/service-account for
GSC/Inspection/Indexing, Tier 2 GA4, Tier 3 Google Ads for Keyword Planner). This
scaffold does not yet implement the Google API clients or the WeasyPrint/matplotlib
report pipeline. On any `google` subcommand, check for the relevant credential env
vars (`GOOGLE_API_KEY` for Tier 0; a service-account JSON path or OAuth token for
Tier 1+) and, if missing, explain exactly which tier and credential is needed rather
than attempting the call.

## Extension-gated commands

Each of these requires its extension's install script to have been run successfully
first (they check for and explain missing API credentials):

| Subcommand | Install script |
|---|---|
| `image-gen ...` | `extensions/banana/install.sh` |
| `firecrawl ...` | `extensions/firecrawl/install.sh` |
| `dataforseo ...` | `extensions/dataforseo/install.sh` |
| `ahrefs ...` | `extensions/ahrefs/install.sh` |
| `bing ...` | `extensions/bing-webmaster/install.sh` |
| `profound ...` | `extensions/profound/install.sh` |
| `seranking ...` | `extensions/seranking/install.sh` |
| `unlighthouse <url>` | `extensions/unlighthouse/install.sh` |

For any of these, if the extension hasn't been installed/configured, tell the user to
run the install script shown above and stop — do not fabricate API results. Once an
extension's MCP server is actually registered, wire its tool calls in here.
`unlighthouse` is the one exception with real local execution today: after running
its install script, invoke it with `npx unlighthouse --site <url> ...` (mapping
`--device`/`--max-routes`/`--output-dir` flags through) from
`extensions/unlighthouse/`.
