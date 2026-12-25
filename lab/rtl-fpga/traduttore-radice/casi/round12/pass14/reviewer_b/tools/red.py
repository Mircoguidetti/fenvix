"""red.py FILE TOP REGEX [CLK]: shortest text whose 'outcome: details' still matches REGEX. Removes statements, begin/end blocks, lines, operands"""
import sys,os,re,random,time
sys.path[:0]=[os.environ["FRONT"]]; os.environ.setdefault("FRONT_PLAIN","all")
import check
from concurrent.futures import ThreadPoolExecutor
f,top,rx=sys.argv[1:4]; ck=sys.argv[4] if len(sys.argv)>4 else "clk=2"; T=time.time(); LIM=float(os.environ.get("LIM","95"))
def ok(t,k=0):
    g=f"{os.environ['TMPDIR']}/red_{os.getpid()}_{k}.sv"; open(g,"w").write(t); o,d,_=check.apart(60,[g],top,[],ck); return bool(re.search(rx,f"{o}: {d}"))
t=open(f).read(); assert ok(t),"does not match"
def cands(t):
    out=[]
    for m in re.finditer(r"\bbegin\b",t):   # block and its content
        d=0
        for x in re.finditer(r"\b(begin|end|case[zx]?|endcase)\b",t[m.start():]):
            d+= {"begin":1,"end":-1}.get(x[0],0)
            if d==0: e=m.start()+x.end(); out.append((m.start(),e,";")); out.append((m.start(),e,t[m.start()+5:e-3])); break
    for m in re.finditer(r"[^;\n]*;",t): out.append((m.start(),m.end(),"")); 
    for m in re.finditer(r"[^\n]*\n",t): out.append((m.start(),m.end(),""))
    st=[]
    for i,c in enumerate(t):
        if c in "([{": st.append(i)
        elif c in ")]}" and st:
            j=st.pop()
            if c==")": out+= [(j,i+1,"a"),(j,i+1,"1"),(j,i+1,"(b)")]; m=re.match(r"\((.*?) (\S+) (.*)\)$",t[j:i+1]);
            if c==")" :
                s=t[j+1:i]; dd=0
                for q,z in enumerate(s):
                    dd+=(z in "([{")-(z in ")]}")
                    if dd==0 and z==" " : out+=[(j,i+1,s[:q]),(j,i+1,s[q+1:])]
    return [c for c in out if len(t[c[0]:c[1]].strip())>len(c[2])]
with ThreadPoolExecutor(2) as p:
    go=True
    while go and time.time()-T<LIM:
        go=False; cs=sorted(set(cands(t)),key=lambda c:(c[1]-c[0]-len(c[2])),reverse=True); i=0
        while i<len(cs) and time.time()-T<LIM:
            two=cs[i:i+2]; i+=2; r=list(p.map(lambda x:ok(t[:x[1][0]]+x[1][2]+t[x[1][1]:],x[0]),enumerate(two)))
            for x,good in zip(two,r):
                if good: t=t[:x[0]]+x[2]+t[x[1]:]; go=True; break
            if any(r): cs=sorted(set(cands(t)),key=lambda c:(c[1]-c[0]-len(c[2])),reverse=True); i=max(0,i-2) 
open(f.replace(".sv","")+"_red.sv","w").write(t); print(t)
