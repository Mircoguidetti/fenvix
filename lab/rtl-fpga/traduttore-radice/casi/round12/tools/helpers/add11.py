import sys; sys.path.insert(0,"."); import check,os
from concurrent.futures import ThreadPoolExecutor
src,out=sys.argv[1:3]; C="../casi/"; W=[l.rstrip("\n").split("\t") for l in open(src)]
def one(r): return r,check.apart(200,[os.path.abspath(C+r[0])],r[1],(None if r[2]=="" else [] if r[2]=="-" else r[2].split(",")) if r[3] else None,r[3] or None,[])
with ThreadPoolExecutor(int(os.environ.get("J","3"))) as p, open(out,"a") as h:
    for r,(o,t,s) in p.map(one,W):
        r[5]=o; h.write("\t".join(r)+"\n"); h.flush()
        if o in check.FAILED or s>60: print(o,r[0],r[1],round(s),t[:300],flush=True)
print("END",len(W))
