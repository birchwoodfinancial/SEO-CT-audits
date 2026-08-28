# SEO-CT-audits

Claude SEO — a Claude Code plugin that adds a `/seo` command family for full-site SEO
audits, technical SEO, content E-E-A-T, schema markup, GEO/AI-search optimization,
local SEO, backlinks, and more.

## Quick start

```
/seo setup    # create the isolated Python runtime + Playwright Chromium (once)
/seo doctor   # verify the runtime without changing anything
/seo audit https://example.com
```

See [`docs/COMMANDS.md`](docs/COMMANDS.md) for the full command reference.

## Layout

```
.claude-plugin/plugin.json   Plugin manifest
commands/seo.md              /seo dispatcher — routes every subcommand
agents/                      15 specialist subagents (8 always-on + 7 conditional)
                              used by /seo audit and single-domain deep dives
scripts/crawl.py             Same-domain crawler + on-page/technical signal extractor
scripts/setup.sh             Creates .seo-runtime/ (isolated venv) + Playwright Chromium
scripts/doctor.sh            Read-only readiness check
extensions/<name>/install.sh Per-extension setup for paid/keyed data sources
                              (DataForSEO, Ahrefs, Bing Webmaster, Profound, SE Ranking,
                              Firecrawl, Gemini image-gen) plus Unlighthouse (no key needed)
docs/COMMANDS.md              Canonical command spec
docs/AUDIT-FRAMEWORK.md       The 10-principle PERCEIVE/ANALYZE/VALIDATE/ACT
                               synthesis methodology /seo audit and /seo page follow
```

## Status

This is an early scaffold. `/seo setup`, `/seo doctor`, `/seo audit`, `/seo page`,
`/seo technical`, `/seo content`, `/seo schema`, `/seo images`, and `/seo sitemap` work
against the bundled crawler and subagents. Commands that depend on paid or
credentialed third-party APIs (Google Search Console/GA4/Ads, DataForSEO, Ahrefs,
Bing Webmaster, Profound, SE Ranking, Firecrawl, Gemini) are wired up to check for
credentials and explain what's missing, but don't yet call those APIs — see
`commands/seo.md` for exactly what's implemented vs. stubbed, and each
`extensions/<name>/install.sh` for what it needs to go live.
