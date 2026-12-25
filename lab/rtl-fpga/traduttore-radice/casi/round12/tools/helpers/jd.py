# jd.py FILE... : judge them 3 at a time with FRONT_PLAIN=all; top = last module or the one with the name of the file
import sys,os,re; os.environ.setdefault("FRONT_PLAIN","all"); sys.path.insert(0,"."); sys.setrecursionlimit(20000); import check; from concurrent.futures import ThreadPoolExecutor
def one(f):
    t=open(f).read(); ms=re.findall(r"^\s*module\s+(\w+)",t,re.M); b=os.path.basename(f).rsplit(".",1)[0]; top=b if b in ms else "t" if "t" in ms else ms[-1]
    o,x,s=check.apart(150,[f],top); return f,top,o,x,s
N=int(os.environ.get("N","260"))
with ThreadPoolExecutor(3) as p:
    for f,top,o,x,s in p.map(one,sys.argv[1:]): print("/".join(f.split("/")[-2:]),top,"|",o,f"{s:.0f}s","|",x[:N],flush=True)
