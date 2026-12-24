"""reduce.py FILE TOP CLOCK OUT ESITO: toglie pezzi di testo (istruzioni, blocchi begin..end) finche' l'esito di jd resta lo stesso"""
import os, re, sys, tempfile
os.environ["FRONT"] = os.environ["F"]; sys.path[:0] = [os.path.dirname(os.path.abspath(__file__)), os.environ["F"]]
import jd; jd.VARIANTS = {"serie": []} if sys.argv[5] == "DIFF" else {"serie": [], "pub": ["--public-flat-rw"]}
f, top, clk, out, want = sys.argv[1:6]; text = open(f).read(); C = jd.parse_clocks(clk)
def ok(t):
    p = f"{os.environ['TMPDIR']}/red_{os.getpid()}.sv"; open(p, "w").write(t); r = jd.apart(40, [p], top, C, 60, (1, 2)); return r[0] == want
assert ok(text)
def spans(t):
    toks = [(m.group(), m.start(), m.end()) for m in re.finditer(r"\bbegin\b|\bend\b|\bcase\b|\bendcase\b|;", t)]; st = []; out = []; last = t.index(";") + 1
    for w, a, b in toks:
        if b <= last: continue
        if w in ("begin", "case"): st.append((last, a, b)); last = b
        elif w in ("end", "endcase"):
            if st: s = st.pop(); out.append((s[0], b)); out.append(("unwrap", s, a, b)) if w == "end" else None; last = b
        else: out.append((last, b)); last = b
    return out
changed = True
while changed:
    changed = False
    for s in sorted(spans(text), key=lambda s: -(s[1] - s[0]) if s[0] != "unwrap" else 0):
        if s[0] == "unwrap": t = text[:s[1][0]] + " begin " + text[s[1][2]:]
        else: t = text[:s[0]] + (" ;" if re.search(r"(else|\)|:)\s*$", text[:s[0]]) else "") + text[s[1]:]
        if t != text and len(t) < len(text) and ok(t): text = t; changed = True; break
    for m in list(re.finditer(r"\(([^()]*?) [-+&|^] ([^()]*?)\)", text)) if not changed else ():
        for g in (1, 2):
            t = text[:m.start()] + m.group(g) + text[m.end():]
            if ok(t): text = t; changed = True; break
        if changed: break
open(out, "w").write(text); print(text)
