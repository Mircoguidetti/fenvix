import json, re, collections
r = {k: {tuple(x[:2]): x[2:] for x in map(json.loads, open(f"/tmp/rev_g15_c/tmp/{k}.jsonl"))} for k in ("old", "new")}; c = collections.Counter()
for k in r["old"].keys() & r["new"].keys():
    a, b = r["old"][k], r["new"][k]
    if a[0] in ("stop","noref","BROKEN") or b[0] in ("stop","noref","BROKEN"): c["both " + str(b[0]) if a == b else "changed"] += 1; a == b or print(k, a, b); continue
    c["same net" if a[0] == b[0] else "other net"] += 1
    if a[0] != b[0]: print("NET", k, a[0], b[0])
    w = lambda xs: {re.sub(r"[:(].*", "", x)[:110] for x in xs}
    if w(a[1]) != w(b[1]): print("NOTES", k, "lost", w(a[1]) - w(b[1]), "new", w(b[1]) - w(a[1]))
print(c)
