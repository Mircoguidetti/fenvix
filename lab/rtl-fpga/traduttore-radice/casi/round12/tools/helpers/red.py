# red.py FILE TOP OUTCOME OUT: removes pieces of a circuit while the judge says OUTCOME
import sys,os,re; sys.path.insert(0,"."); sys.setrecursionlimit(20000); import check,time
from concurrent.futures import ThreadPoolExecutor
f,top,want,out=sys.argv[1:5]; W=int(os.environ.get("J","3")); d=os.path.dirname(os.path.abspath(out)); n=[0]
def ok(t):
    if os.environ.get("KEEP","") not in t: return False
    n[0]+=1; p=f"{d}/red_{os.getpid()}_{n[0]}.sv"; open(p,"w").write(t)
    try: return check.apart(60,[p],top)[0]==want
    finally: os.remove(p)
s=open(f).read(); assert ok(s),"not that outcome"
def cuts(s):
    P=[m.end() for m in re.finditer(r";|\bbegin\b|\bend\b|\n",s)]; P=[0]+P+[len(s)]; P=sorted(set(P)); k=max(1,len(P)//4)
    while k:
        for i in range(0,len(P)-k,k): yield P[i],P[i+k],""
        k//=2
    for m in re.finditer(r"\bif \(",s):   # if (..) X -> X
        e=m.end(); q=1
        while q and e<len(s): q+={"(":1,")":-1}.get(s[e],0); e+=1
        yield m.start(),e,""
    st=[]
    for i,c in enumerate(s):
        if c=="(": st.append(i)
        elif c==")" and st:
            a=st.pop()
            if i-a>4:
                yield a,i+1,"1'b1"; yield a,i+1,"x"
                q=0
                for j in range(a+1,i):
                    q+={"(":1,")":-1,"{":1,"}":-1,"[":1,"]":-1}.get(s[j],0)
                    if q==0 and s[j]==" ": yield a+1,j,""; yield j,i,""
end=time.time()+float(os.environ.get("T","105")); again=True
while again and time.time()<end:
    again=False; C=list(cuts(s)); i=0
    while i<len(C) and time.time()<end:
        with ThreadPoolExecutor(W) as p: R=list(p.map(lambda c: ok(s[:c[0]]+c[2]+s[c[1]:]),C[i:i+W]))
        if any(R): c=C[i+R.index(True)]; s=s[:c[0]]+c[2]+s[c[1]:]; open(out,"w").write(s); again=True; L=list(cuts(s)); C=L; i=min(i,len(C)-1); 
        else: i+=W
    
open(out,"w").write(s); print("done" if not again else "time",len(s))
