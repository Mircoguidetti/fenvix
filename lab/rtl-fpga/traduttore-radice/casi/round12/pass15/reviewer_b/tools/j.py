"""j.py [-w] FILE... : every module of the files whose name starts with t_ is judged as a top, 2 at a time. A file may hold many tops: //TOP clk=2,... after the module name"""
import sys,os,re,time
sys.path.insert(0,os.environ["FRONT"]); os.environ.setdefault("FRONT_PLAIN","all")
import check
from concurrent.futures import ThreadPoolExecutor
def one(j):
    f,t,c,r=j; s=time.time(); o,d,_=check.apart(100,[f],t,r,c); return f,t,o,d,time.time()-s
jobs=[]
W=int(os.environ.get("W","700"))
for f in sys.argv[1:]:
    txt=open(f,errors="replace").read()
    for m in re.finditer(r"^module\s+(t_\w+).*?(?://CLK (\S+)(?: (\S+))?)?$",txt,re.M): jobs.append((os.path.abspath(f),m[1],m[2],m[3].split(",") if m[3] else ([] if m[2] else None)))
with ThreadPoolExecutor(2) as p:
    for f,t,o,d,s in p.map(one,jobs): print(f"{os.path.basename(f)}:{t} | {o} | {s:.0f}s | {d[:W]}",flush=True)
