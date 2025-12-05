"""
olx_scraper.py
Scrapes OLX search results for a given query URL and prints title, description, price in table format.

Notes:
- OLX may block automated requests. This script uses a browser-like User-Agent and respectful pauses.
- If the HTML is rendered with JavaScript (dynamic), consider using Playwright or Selenium to render the page.
- This script intentionally ignores images.
"""

import requests
from bs4 import BeautifulSoup
import pandas as pd
import time
import sys
from tabulate import tabulate

HEADERS = {
    "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36",
    "Accept-Language": "en-US,en;q=0.9",
}

def fetch_html(url, retries=3, backoff=1.0):
    for attempt in range(retries):
        try:
            r = requests.get(url, headers=HEADERS, timeout=15)
            if r.status_code == 200:
                return r.text
            else:
                print(f"Warning: HTTP {r.status_code} for {url}", file=sys.stderr)
        except Exception as e:
            print("Request error:", e, file=sys.stderr)
        time.sleep(backoff * (attempt + 1))
    raise RuntimeError("Failed to fetch URL after retries")

def parse_search_results(html):
    soup = BeautifulSoup(html, "html.parser")
    results = []

    # OLX uses different templates depending on region and A/B tests.
    # We'll try a few strategies to find ad cards.

    # Strategy 1: look for list items / divs that look like ad cards
    candidates = soup.find_all(["a", "div"], class_=lambda c: c and ("offer" in c or "EIR5N" in c or "ads__item" in c or "css" in c))
    if not candidates:
        # fallback: find all links that look like ad links (contain '/item/')
        candidates = [a for a in soup.find_all("a", href=True) if "/item/" in a['href'] or "/d/" in a['href']]

    seen = set()
    for node in candidates:
        # try to extract title, price and description
        try:
            # title
            title = None
            if node.name == "a":
                title = node.get_text(separator=" ", strip=True)
            else:
                # try to find a heading inside
                th = node.find(["h2","h3","h4","span"], recursive=True)
                if th:
                    title = th.get_text(strip=True)
            # price
            price = None
            # common price containers
            price_node = node.find(lambda tag: tag.name in ["span","p","div"] and tag.get_text(strip=True).startswith("₹")) if node else None
            if price_node:
                price = price_node.get_text(strip=True)
            else:
                # search for any text with digits and a currency symbol
                txt = node.get_text(" ", strip=True)
                import re
                m = re.search(r"(₹[\s\d,]+)", txt)
                if m:
                    price = m.group(1)
            # description (short)
            desc = ""
            # try to find a description paragraph
            p = node.find("p")
            if p:
                desc = p.get_text(strip=True)
            else:
                desc = " ".join(node.get_text(" ", strip=True).splitlines())[:200]

            # href
            href = node.get("href") if node.name == "a" else None
            if href and href.startswith("/"):
                href = "https://www.olx.in" + href

            key = (title, price, desc, href)
            if key in seen or not title:
                continue
            seen.add(key)
            results.append({"title": title, "description": desc, "price": price or "", "url": href or ""})
        except Exception:
            continue

    # If results empty, try to parse JSON embedded in page (common pattern)
    if not results:
        import json, re
        scripts = soup.find_all("script")
        for s in scripts:
            text = s.string or ""
            if "window.__INITIAL_STATE__" in text or "window.__PRELOADED_STATE__" in text or "application/ld+json" in text:
                try:
                    # try to extract JSON blob
                    jmatch = re.search(r'(\{.*"items".*\})', text, flags=re.S)
                    if jmatch:
                        blob = json.loads(jmatch.group(1))
                        # user may tweak extraction here
                except Exception:
                    continue

    return results

def run(url, limit=20):
    html = fetch_html(url)
    rows = parse_search_results(html)
    if not rows:
        print("No results found by heuristic parser. OLX may require JS rendering; try using Playwright/Selenium.", file=sys.stderr)
    df = pd.DataFrame(rows[:limit])
    if df.empty:
        print("No data parsed. Exiting.")
        return
    print(tabulate(df, headers="keys", tablefmt="github", showindex=False))

if __name__ == "__main__":
    import argparse
    p = argparse.ArgumentParser(description="Scrape OLX search results for title, description, price")
    p.add_argument("url", nargs="?", default="https://www.olx.in/items/q-car-cover?isSearchCall=true", help="OLX search URL")
    args = p.parse_args()
    run(args.url)
