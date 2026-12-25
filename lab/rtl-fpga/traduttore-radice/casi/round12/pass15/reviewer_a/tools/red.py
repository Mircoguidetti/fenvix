"""python3 -I red.py FILE OUT OUTCOME: takes statements and lines away while the judge still says OUTCOME"""
import sys,os,re,tempfile,time
sys.path.insert(0,os.environ["FRONT"]); os.environ["FRONT_PLAIN"]=sys.argv[4] if len(sys.argv)>4 else "1"
import check
src=open(sys.argv[1]).read(); want=sys.argv[3]; start=time.time()
def ok(t):
    f=tempfile.mkdtemp()+"/t.sv"; open(f,"w").write(t); r=check.apart(60,[f],"t"); return r[0]==want
assert ok(src)
def cands(t):
    for m in re.finditer(r"always\w*[^;]*?if \([^()]*\) [^;]*;|assign [^;]*;|\b\w+ = [^;]*;|if \([^()]*\) ",t): yield t[:m.start()]+(";" if "=" in m.group() and m.group()[0]!="a" else "")+t[m.end():]
    for m in re.finditer(r"\(([^()]*)\)",t): 
        for x in ("a","d","e","f","1'b1"): yield t[:m.start()]+x+t[m.end():] if re.search("[&|^+]",m.group()) else None
    for a,b in ((" + 1",""),(" ^ d[0]",""),(" | e","")):
        for m in re.finditer(re.escape(a),t): yield t[:m.start()]+b+t[m.end():]
go=True
while go and time.time()-start<95:
    go=False
    for c in cands(src):
        if time.time()-start>95: break
        if c and c!=src and len(c)<len(src) and ok(c): src=c; go=True; break
open(sys.argv[2],"w").write(src); print(src)
