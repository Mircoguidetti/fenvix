"""jj.py FILE... : like j.py, but every line that starts with `module t_` is a circuit of its own, with the other lines before it (helpers). Written in findings/x/<file>/<top>.sv"""
import sys,os,re,time
sys.path.insert(0,os.environ["FRONT"]); os.environ.setdefault("FRONT_PLAIN","all")
import check
from concurrent.futures import ThreadPoolExecutor
W=int(os.environ.get("W","600")); jobs=[]
for f in sys.argv[1:]:
    d="/tmp/rev_g16_a/findings/x/"+os.path.basename(f)[:-3]; os.makedirs(d,exist_ok=True); help_=[]
    for l in open(f):
        m=re.match(r"module\s+(t_\w+)",l)
        if not m: help_.append(l); continue
        p=f"{d}/{m[1]}.sv"; open(p,"w").write("".join(help_)+l); c=re.search(r"//CLK (\S+)(?: (\S+))?",l); jobs.append((p,m[1],c and c[1],c[2].split(",") if c and c[2] else [] if c else None))
def one(j):
    f,t,c,r=j; s=time.time(); o,d,_=check.apart(100,[f],t,r,c); return f,t,o,d,time.time()-s
with ThreadPoolExecutor(1) as p:
    for f,t,o,d,s in p.map(one,jobs): print(f"{os.path.basename(os.path.dirname(f))}:{t} | {o} | {s:.0f}s | {d[:W]}",flush=True)
