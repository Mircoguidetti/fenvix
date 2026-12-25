. /tmp/rev_g14_c/tools/env.sh
python3 -I /tmp/rev_g14_c/tools/cmp.py new $1 $2 $3 & a=$!; python3 -I /tmp/rev_g14_c/tools/cmp.py old $1 $2 $3 & wait
python3 - $1 $3 <<'P'
import json,sys,collections
n,o=(json.load(open(f"/tmp/rev_g14_c/tmp/{w}_{sys.argv[1]}_{sys.argv[2]}.json")) for w in ("new","old")); c=collections.Counter()
for s in n:
    k=(o[s][0],n[s][0],"same" if o[s][1]==n[s][1] else "DIFF"); c[k]+=1
    if k[2]=="DIFF": print(s,k,o[s][1][:150] if o[s][0]!="ok" else "",n[s][1][:150] if n[s][0]!="ok" else "")
    elif set(x[:70] for x in o[s][2])-set(x[:70] for x in n[s][2]): c["gone"]+=1; print(s,"GONE",[x[:170] for x in o[s][2] if x[:70] not in {y[:70] for y in n[s][2]}])
print(sys.argv[1],dict(c))
P
