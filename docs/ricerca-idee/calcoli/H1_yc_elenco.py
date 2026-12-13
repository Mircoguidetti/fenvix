#!/usr/bin/env python3
"""H1: elenca le aziende YC 2026 (fonti H038-H041) che toccano un tema (regex sul testo). Uso: H1_yc_elenco.py "<regex>" """
import json, pathlib, re, sys
F = pathlib.Path(__file__).resolve().parent.parent / "fonti"
rx = re.compile(sys.argv[1], re.I)
for n in ["H038-yc-w2026", "H039-yc-x2026", "H040-yc-s2026", "H041-yc-f2026"]:
    t = (F / f"{n}.txt").read_text(); d = json.loads(t[t.index("---\n") + 4:], strict=False)
    for a in d:
        s = (a.get("one_liner") or "") + " || " + (a.get("long_description") or "")
        if rx.search(s):
            print(f"[{n[:4]}] {a['name']}: {a.get('one_liner')} | tags={a.get('tags')} | team={a.get('team_size')}")
