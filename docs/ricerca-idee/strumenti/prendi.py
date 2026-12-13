#!/usr/bin/env python3
"""Scarica una pagina intera e salva TUTTO il testo (niente riassunti).

Uso: python3 -I prendi.py <id> <url>
Salva in docs/ricerca-idee/fonti/<id>.txt con in testa URL, data e stato HTTP.
Stampa il numero di righe e di parole, per poi leggerla tutta con sed -n a blocchi.
"""
import datetime
import pathlib
import subprocess
import sys

from bs4 import BeautifulSoup

ROOT = pathlib.Path(__file__).resolve().parent.parent / "fonti"
UA = "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36"


def main():
    pid, url = sys.argv[1], sys.argv[2]
    tmp = pathlib.Path("/tmp/prendi_raw")
    tmp.mkdir(exist_ok=True)
    raw = tmp / pid
    r = subprocess.run(
        ["curl", "-sSL", "--max-time", "60", "-A", UA, "-o", str(raw), "-w", "%{http_code} %{content_type}", url],
        capture_output=True, text=True)
    code = r.stdout.strip()
    data = raw.read_bytes() if raw.exists() else b""
    if "pdf" in code.lower() or data[:4] == b"%PDF":
        out = subprocess.run(["pdftotext", "-layout", str(raw), "-"], capture_output=True, text=True).stdout
    else:
        soup = BeautifulSoup(data, "html.parser")
        for t in soup(["script", "style", "noscript", "svg"]):
            t.decompose()
        lines = [l.strip() for l in soup.get_text("\n").splitlines()]
        out = "\n".join(l for l in lines if l)
    head = f"URL: {url}\nScaricata: {datetime.datetime.now(datetime.UTC):%Y-%m-%d %H:%M} UTC\nHTTP: {code} {r.stderr.strip()}\n---\n"
    ROOT.mkdir(parents=True, exist_ok=True)
    (ROOT / f"{pid}.txt").write_text(head + out)
    print(f"{pid}: HTTP {code} righe={out.count(chr(10))+1} parole={len(out.split())}")


if __name__ == "__main__":
    main()
