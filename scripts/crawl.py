#!/usr/bin/env python3
"""Same-domain crawler + on-page/technical signal extractor for the Claude SEO plugin.

Fetches pages with `requests`/`BeautifulSoup` (fast, works without a browser) and emits
one JSON document describing every crawled page: title, meta description, canonical,
robots meta, headings, word count, images (src/alt/dimensions), JSON-LD schema blocks,
Open Graph tags, hreflang tags, and internal link graph. The orchestrating /seo command
and its specialist subagents read this JSON rather than re-fetching pages themselves.

Usage:
    python3 crawl.py <url> [--max-pages N] [--delay SECONDS] [--out FILE]
"""
import argparse
import json
import re
import sys
import time
from collections import deque
from urllib.parse import urljoin, urlparse

import requests
from bs4 import BeautifulSoup

DEFAULT_UA = (
    "Mozilla/5.0 (compatible; ClaudeSEOAudit/0.1; "
    "+https://github.com/owenoshea/SEO-CT-audits)"
)


def same_domain(url, root_netloc):
    return urlparse(url).netloc == root_netloc


def extract_page(url, html, status, elapsed):
    soup = BeautifulSoup(html, "lxml")

    title = soup.title.string.strip() if soup.title and soup.title.string else None

    def meta(name=None, prop=None):
        tag = soup.find("meta", attrs={"name": name} if name else {"property": prop})
        return tag["content"].strip() if tag and tag.get("content") else None

    canonical_tag = soup.find("link", rel="canonical")
    canonical = (
        canonical_tag["href"].strip()
        if canonical_tag and canonical_tag.get("href")
        else None
    )

    robots_meta = meta(name="robots")

    headings = {
        f"h{n}": [h.get_text(strip=True) for h in soup.find_all(f"h{n}")]
        for n in range(1, 4)
    }

    text = soup.get_text(" ", strip=True)
    word_count = len(text.split())

    images = []
    for img in soup.find_all("img"):
        alt = img.get("alt")
        images.append(
            {
                "src": img.get("src"),
                "alt": alt,
                "has_alt": bool(alt and alt.strip()),
                "width": img.get("width"),
                "height": img.get("height"),
                "loading": img.get("loading"),
            }
        )

    schema_blocks = []
    for script in soup.find_all("script", type="application/ld+json"):
        try:
            schema_blocks.append(json.loads(script.string))
        except Exception:
            schema_blocks.append({"_parse_error": True, "raw": (script.string or "")[:200]})

    def schema_types(blocks):
        types = []
        for b in blocks:
            if isinstance(b, dict):
                t = b.get("@type")
                if isinstance(t, list):
                    types.extend(t)
                elif t:
                    types.append(t)
            elif isinstance(b, list):
                types.extend(schema_types(b))
        return types

    hreflang = [
        {"hreflang": l.get("hreflang"), "href": l.get("href")}
        for l in soup.find_all("link", rel="alternate")
        if l.get("hreflang")
    ]

    og = {
        m["property"]: m.get("content")
        for m in soup.find_all("meta", property=re.compile(r"^og:"))
    }

    links = [urljoin(url, a["href"]) for a in soup.find_all("a", href=True)]

    description = meta(name="description")

    return {
        "url": url,
        "status": status,
        "response_time_ms": round(elapsed * 1000),
        "title": title,
        "title_length": len(title) if title else 0,
        "meta_description": description,
        "meta_description_length": len(description) if description else 0,
        "canonical": canonical,
        "robots_meta": robots_meta,
        "headings": headings,
        "h1_count": len(headings["h1"]),
        "word_count": word_count,
        "images": images,
        "images_missing_alt": sum(1 for i in images if not i["has_alt"]),
        "schema_types": schema_types(schema_blocks),
        "schema_raw": schema_blocks,
        "hreflang": hreflang,
        "open_graph": og,
        "links": links,
    }


def crawl(start_url, max_pages=500, delay=0.2, timeout=15):
    root_netloc = urlparse(start_url).netloc
    seen = set()
    queue = deque([start_url])
    pages = []
    session = requests.Session()
    session.headers.update({"User-Agent": DEFAULT_UA})

    while queue and len(pages) < max_pages:
        url = queue.popleft()
        if url in seen:
            continue
        seen.add(url)

        try:
            start = time.time()
            resp = session.get(url, timeout=timeout, allow_redirects=True)
            elapsed = time.time() - start
        except requests.RequestException as exc:
            pages.append({"url": url, "status": None, "error": str(exc)})
            continue

        content_type = resp.headers.get("content-type", "")
        if "text/html" not in content_type:
            pages.append({"url": url, "status": resp.status_code, "skipped": "non-html"})
            continue

        page = extract_page(resp.url, resp.text, resp.status_code, elapsed)
        pages.append(page)

        for link in page["links"]:
            parsed = urlparse(link)
            clean = parsed._replace(fragment="").geturl()
            if same_domain(clean, root_netloc) and clean not in seen:
                queue.append(clean)

        time.sleep(delay)

    return {"start_url": start_url, "pages_crawled": len(pages), "pages": pages}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("url")
    parser.add_argument("--max-pages", type=int, default=500)
    parser.add_argument("--delay", type=float, default=0.2)
    parser.add_argument("--out", default=None)
    args = parser.parse_args()

    result = crawl(args.url, max_pages=args.max_pages, delay=args.delay)
    output = json.dumps(result, indent=2, default=str)

    if args.out:
        with open(args.out, "w") as f:
            f.write(output)
    else:
        print(output)


if __name__ == "__main__":
    sys.exit(main())
