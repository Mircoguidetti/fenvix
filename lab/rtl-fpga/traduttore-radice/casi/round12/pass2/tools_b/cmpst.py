import json,sys,collections,re
for g in sys.argv[1:]:
    a,b=(json.load(open(f"/tmp/rev_g12p2_b/logs/st_{x}_{g}.json")) for x in ("old","new")); c=collections.Counter(); ex=collections.defaultdict(list)
    for s in a:
        k=(a[s][0],b[s][0]); c[k]+=1
        if a[s][0]!=b[s][0]: ex[k+(re.sub(r"\d+|\w+\.[\w.]+|\(\w+\.?\w* dep","#",str((b[s] if b[s][0]!="ok" else a[s])[1]))[:110],)].append(s)
    print(g,dict(c)); [print("  ",k,len(v),v[:8]) for k,v in ex.items()]
