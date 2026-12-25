"""many.py KIND SEED N1,N2,.. : N random modules of one generator side by side under one top with shared inputs; seconds of translation and of notes, to see what grows faster than the size"""
import sys,os,re,random,importlib,tempfile,time,shutil
sys.path[:0]=[os.environ["FRONT"],"/tmp/rev_g15_b/tools"]; sys.setrecursionlimit(20000)
import fuzz,check,tree,netlist,scale
def make(kind,s):
    n=f"c{s}"; r=random.Random(f"{kind}{s}")
    try: return n,importlib.import_module(kind).make(n,r) if kind.startswith("g_") and os.path.exists(f"/tmp/rev_g15_b/tools/{kind}.py") else fuzz.GENERATORS[kind](n,r)
    except KeyError: raise
def ports(t,n):
    m=re.search(rf"\bmodule\s+{n}\s*(?:#\(.*?\))?\s*\(",t); i=m.end(); d=0; cur=""; out=[]
    while True:
        c=t[i]
        if c in "([{": d+=1
        if c in ")]}":
            if d==0: break
            d-=1
        if c=="," and d==0: out.append(cur); cur=""
        else: cur+=c
        i+=1
    out.append(cur); res=[]; last=""
    for p in out:
        p=p.strip(); m=re.match(r"(input|output|inout)\b(.*?)(\S+)$",p,re.S)
        if m: last=(m[1],m[2]); res.append((m[1],m[2].strip(),m[3]))
        else: res.append((last[0],last[1].strip(),p))
    return res
def top(kind,seed,n):
    good=0; body=[]; ins={}; mods=[]; outs=[]; s=seed
    while good<n:
        nm,t=make(kind,s); s+=1
        d=tempfile.mkdtemp(); f=d+"/t.sv"; open(f,"w").write(t)
        try: tree.verilator([f],nm,d); tr=tree.load(d,([f],nm,())); netlist.translate(tr,check.periods(netlist.clocks_of(tr)[0])[0],None,False,True)
        except (tree.Stop,tree.NoReference): continue
        finally: shutil.rmtree(d)
        ps=ports(t,nm); con=[]
        for a,ty,x in ps:
            ty=ty.replace("reg","").replace("logic","").strip()
            if a=="input": k=x if x.startswith("cl") else x+"_"+re.sub(r"\W","_",ty); ins[k]=ty; con.append(f".{x}({k})")
            else: k=f"o{good}_{x}"; outs.append(f"output {ty} {k}"); con.append(f".{x}({k})")
        mods.append(t); body.append(f" {nm} u{good}({', '.join(con)});"); good+=1
    return "\n".join(mods)+f"\nmodule t({', '.join([f'input {ty} {k}' for k,ty in ins.items()]+outs)});\n"+"\n".join(body)+"\nendmodule\n"
kind,seed=sys.argv[1],int(sys.argv[2]); line=[]
for n in map(int,sys.argv[3].split(",")):
    t=top(kind,seed,n); scale.FAMILIES["x"]=(1,lambda _:t); w=time.time(); r=scale.one("x",1); line.append(f"{n}: "+(r if isinstance(r,str) else f"{r[0]:.1f}+{r[1]:.1f}")+f" (wall {time.time()-w:.0f})")
    if n>=40: open(f"/tmp/rev_g15_b/findings/many_{kind}.sv","w").write(t)
print(kind,"|","; ".join(line),flush=True)
