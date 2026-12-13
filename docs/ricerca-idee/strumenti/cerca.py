#!/usr/bin/env python3
"""Ricerca web di riserva (DuckDuckGo HTML) quando il limite di WebSearch è finito.

Uso: python3 -I cerca.py "parole da cercare"
Stampa fino a 15 risultati: URL vero | titolo | estratto. Non mettere nelle ricerche nomi del progetto o dati privati.
"""
import subprocess
import sys
import urllib.parse

from bs4 import BeautifulSoup

UA = "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36"


def bing(q):
    import base64
    url = "https://www.bing.com/search?q=" + urllib.parse.quote(q) + "&count=15"
    html = subprocess.run(["curl", "-sL", "--max-time", "30", "-A", UA, url], capture_output=True, text=True).stdout
    soup = BeautifulSoup(html, "html.parser")
    out = []
    for li in soup.select("li.b_algo"):
        a = li.select_one("h2 a")
        if not a:
            continue
        href = a.get("href", "")
        u = urllib.parse.parse_qs(urllib.parse.urlparse(href).query).get("u", [""])[0]
        if u.startswith("a1"):
            b = u[2:]
            href = base64.urlsafe_b64decode(b + "=" * (-len(b) % 4)).decode("utf-8", "replace")
        snip = li.select_one("p")
        out.append(f"{href} | {a.get_text(' ', strip=True)[:100]} | {snip.get_text(' ', strip=True)[:200] if snip else ''}")
    return out


def main():
    q = " ".join(sys.argv[1:])
    b = bing(q)
    if b:
        print("\n".join(b[:15]))
        return
    url = "https://html.duckduckgo.com/html/?q=" + urllib.parse.quote(q)
    html = subprocess.run(["curl", "-sL", "--max-time", "30", "-A", UA, url], capture_output=True, text=True).stdout
    soup = BeautifulSoup(html, "html.parser")
    res = soup.select("div.result")
    if not res:
        print("NESSUN RISULTATO (forse bloccato). Byte ricevuti:", len(html))
    for r in res[:15]:
        a = r.select_one("a.result__a")
        if not a:
            continue
        href = a.get("href", "")
        qs = urllib.parse.parse_qs(urllib.parse.urlparse(href).query)
        real = qs.get("uddg", [href])[0]
        snip = r.select_one(".result__snippet")
        print(f"{real} | {a.get_text(' ', strip=True)[:100]} | {snip.get_text(' ', strip=True)[:200] if snip else ''}")


if __name__ == "__main__":
    main()
