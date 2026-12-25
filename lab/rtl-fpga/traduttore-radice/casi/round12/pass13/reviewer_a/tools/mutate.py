"""mutate.py SEED SECONDS: known circuits with 1-4 small changes of their text, judged; prints what is not same/stop/no reference"""
import os, sys, time, re, random, collections
A = "/tmp/rev_g13_a"; R = os.environ.get("T", A + "/repo") + "/lab/rtl-fpga/traduttore-radice/"; sys.path[:0] = [R + "front"]
os.environ["FRONT_PLAIN"] = "all"
import check
rows = [l.rstrip("\n").split("\t") for l in open(R + "casi/known.tsv") if not l.startswith("#")]
rows = [x for x in rows if "," not in x[0] and x[5] in ("same", "two answers") and ("round12/hunt" in x[0] or "pass12" in x[0] or "run15" in x[0])]; print(len(rows))
CL = [["+", "-", "&", "|", "^", "*"], ["<<", ">>", ">>>"], ["==", "!=", "<", ">", ">="], ["&&", "||"], ["posedge", "negedge"], ["<=", "="], ["always_comb", "always_latch"], ["case", "casez"], ["signed", ""], ["break", "continue"], ["&", "&&"], ["!", "~"], ["else", "else if (^clk)"]]
def mutate(t, r):
    head = t.find(";") + 1
    for _ in range(r.randint(1, 4)):
        body = t[head:]; k = r.randint(0, 5)
        if k <= 1:
            c = r.choice(CL); at = [m for x in c if x for m in re.finditer((r"(?<![<>=!&|+*/~^-])" + re.escape(x) + r"(?![<>=!&|+*/^-])") if not x[0].isalpha() else rf"\b{x}\b", body)]
            if at: m = r.choice(at); body = body[:m.start()] + r.choice([x for x in c if x != m.group(0)]) + body[m.end():]
        elif k == 2:
            at = [*re.finditer(r"(?<![\w'])\d+(?![\w'])", body)]
            if at: m = r.choice(at); body = body[:m.start()] + str(max(0, int(m.group(0)) + r.choice([-1, 1, 1, 2]))) + body[m.end():]
        elif k == 3:
            ids = [m for m in re.finditer(r"(?<![\w.`'$\\])[a-zA-Z_]\w*", body) if len(m.group(0)) <= 4 and m.group(0) not in ("if", "else", "case", "end", "for", "int", "or", "and", "not", "bit", "byte", "reg", "wire", "task", "do")]
            if ids: m, n = r.choice(ids), r.choice(ids); body = body[:m.start()] + n.group(0) + body[m.end():]
        else:
            s = [*re.finditer(r"(?<=[;\n])[^;\n]*(?:<=|=)[^;\n]*;", body)]
            if s:
                m, n = r.choice(s), r.choice(s)
                body = body[:m.start()] + body[m.end():] if k == 5 and r.random() < .3 else body[:n.end()] + " " + m.group(0) + body[n.end():]
        t = t[:head] + body
    return t
s = int(sys.argv[1]); end = time.time() + float(sys.argv[2]); c = collections.Counter()
while time.time() < end:
    r = random.Random(s); x = r.choice(rows); s += 1
    try: t = open(R + "casi/" + x[0]).read()
    except Exception: continue
    if len(t) > 9000 or "$readmem" in t or "$fopen" in t or "$system" in t or "import \"DPI" in t: continue
    n = mutate(t, r)
    if n == t: continue
    f = f"{A}/tmp/mu{s}.sv"; open(f, "w").write(n); resets = None if not x[2] else [] if x[2] == "-" else x[2].split(",")
    o, d, tm = check.apart(45, [f], x[1], resets if x[3] else None, x[3] or None, [y for y in x[4].split("|") if y]); c[o] += 1
    if o not in ("same", "stop", "no reference", "partial", "two answers"):
        os.replace(f, f"{A}/findings/rnd/mu{s}.sv"); print(f"mu{s} {x[1]} {x[2]}|{x[3]}|{x[4]} <{x[0]}> {o} {tm}s {d[:700]}", flush=True)
    elif tm > 40: print(f"mu{s} slowish {o} {tm} {x[0]}", flush=True)
    if os.path.exists(f): os.remove(f)
print("TOTAL", dict(c), "last", s)
