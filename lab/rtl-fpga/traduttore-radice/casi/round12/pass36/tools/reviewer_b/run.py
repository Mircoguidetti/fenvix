"""run.py FILE.sv...: every file has a module named as the file. First line //C clocks"""
import os,sys
sys.path.insert(0,os.environ["FR"])
sys.setrecursionlimit(20000)
from concurrent.futures import ThreadPoolExecutor
import check
def one(f):
    t=open(f).read(); n=os.path.basename(f)[:-3]
    c=t.partition("\n")[0][4:].strip() if t.startswith("//C ") else None
    c,_,r=c.partition(" ") if c else (None,None,"")
    return f,check.apart(100,[f],n,r.split() if c else None,c)
if __name__=="__main__":
    with ThreadPoolExecutor(2) as p:
        for f,(o,t,s) in p.map(one,sys.argv[1:]): print(os.path.basename(f),"|",o,"|",t[:700],"|",round(s,1),"s",flush=True)
