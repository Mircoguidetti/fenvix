"""kl.py LISTFILE|OUTCOME [write]: known rows of a list "file top" or with this outcome, judged now (after env.sh: against -O0 too); write: new outcomes in known.tsv"""
import sys,os,collections; F=os.environ.get('FENVIX','/home/claude/fenvix')+'/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0,F); sys.setrecursionlimit(20000); os.chdir(F)
import check; from concurrent.futures import ThreadPoolExecutor
P=F+'/../casi/known.tsv'; lines=open(P).read().splitlines(); R=[l.split('\t') for l in lines if not l.startswith('#')]
w=sys.argv[1]; want={tuple(l.split()[:2]) for l in open(w)} if os.path.exists(w) else None
L=[x for x in R if ((x[0],x[1]) in want if want is not None else x[5]==w)]; c=collections.Counter()
def one(x):
    f,t,r,ck,d,o=x; return x,check.apart(150,[os.path.abspath(os.path.join(F,'..','casi',y)) for y in f.split(',')],t,(None if r=='' else [] if r=='-' else r.split(',')) if ck else None,ck or None,[y for y in d.split('|') if y])
with ThreadPoolExecutor(int(os.environ.get("J","4"))) as p:
    for x,(o,t,s) in p.map(one,L):
        c[o]+=1
        if o!=x[5]: print(x[0],x[1],'expected',x[5],'->',o,"|",t[:260],round(s),flush=True); x[5]=o
if "write" in sys.argv: open(P,"w").write("\n".join([l for l in lines if l.startswith("#")]+["\t".join(r) for r in R])+"\n")
print("END",dict(c),flush=True)
