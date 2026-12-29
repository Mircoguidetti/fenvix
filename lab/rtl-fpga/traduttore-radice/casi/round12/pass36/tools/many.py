# COUNT SEED JOBS: the proof alone on known circuits; prints what does not end well
import sys,random,subprocess,os,re
from concurrent.futures import ThreadPoolExecutor
F="../casi/"; rows=[l.split("\t") for l in open(F+"known.tsv").read().splitlines() if l[0]!="#"]
rows=[r for r in rows if r[5]=="same" and not r[4] and "," not in r[0]]; rows=random.Random(int(sys.argv[2])).sample(rows,int(sys.argv[1]))
def one(r):
    try: p=subprocess.run([sys.executable,"proof.py",F+r[0]+":"+r[1],*([r[3]] if r[3] else [])],capture_output=True,text=True,timeout=120)
    except subprocess.TimeoutExpired: return r,"TIME"
    return r,((p.stdout or p.stderr).strip().splitlines() or [""])[-1]
n=ok=0
with ThreadPoolExecutor(int(sys.argv[3])) as pool:
    for r,t in pool.map(one,rows):
        n+=1; good="differ [] | not proved [] |" in t and t.rstrip().endswith("|"); ok+=good
        if not good: print(r[0],r[1],"|",t[:260],flush=True)
print("END",n,"proved in full",ok)
