"""which registers, latches and memories of a circuit are not among the things that the proof compares, though it says nothing. audit.py GENERATOR FIRST LAST | FILES"""
import os,sys,tempfile,shutil,random,re
sys.path.insert(0,os.environ["FR"]); sys.path.insert(0,"/tmp/rev_g36_b/tools"); sys.setrecursionlimit(20000)
import tree as T, netlist, check, proof
def one(f,n,clk=None):
    d=tempfile.mkdtemp()
    try:
        T.verilator([f],n,d); t=T.load(d,([f],n,())); c=check.clocks(clk) if clk else check.periods(netlist.clocks_of(t)[0])[0]
        fnx,net=netlist.translate(t,c,lambda:T.divisions([f],n),False,True); got=set(); models=[]
        class M(proof.Model):
            def __init__(s,*a): super().__init__(*a); models.append(s)
        old=proof.Proof.ask; om=proof.Model; proof.Model=M
        def ask(self,m,rules,pairs,*a): got.update(x[0] for x in pairs); self.same+=len(pairs)
        proof.Proof.ask=ask; p=proof.Proof(net,fnx,d,{net.port(x):y for x,y in c.items()}); proof.Proof.ask=old; proof.Model=om
        if p.reason: return "unread "+p.reason
        m=models[0]; miss=[]
        for v,x in net.names.items():
            to=m.names.get(x)
            if v in net.registers or v in net.latches:
                s=net.shape(v)
                for j in range(s.words()):
                    nm=x+(f"[{j}]" if s.dims and v not in net.memory_ids else "")
                    if nm not in got and x not in got and nm+"" not in got: miss.append((nm,"moving" if to in m.moving else "still" if to else "no name", "live" if (v,j) in net.live else "", "state" if (v,j) in net.state_ids else ""))
        return miss
    except (T.Stop,T.NoReference,RecursionError) as e: return "stop "+str(e)[:60]
    finally: shutil.rmtree(d,ignore_errors=True)
if __name__=="__main__":
    import collections; c=collections.Counter()
    if sys.argv[1].endswith(".sv"): jobs=[(f,os.path.basename(f)[:-3],None) for f in sys.argv[1:]]
    else:
        import fuzz
        def g(s):
            k=sys.argv[1]; txt=__import__(k).make(f"case_{s}",random.Random(s)) if k in("ai","sv2") else fuzz.circuit(s,k)[2]; f=f"/tmp/rev_g36_b/tmp/case_{s}.sv"; open(f,"w").write(txt); clk=txt.partition("\n")[0][4:].split(" ")[0] if txt.startswith("//C ") else None; return f,f"case_{s}",clk
        jobs=(g(s) for s in range(int(sys.argv[2]),int(sys.argv[3])))
    for f,n,k in jobs:
        r=one(f,n,k); c["unread" if str(r).startswith("unread") else "stop" if str(r).startswith("stop") else "miss" if r else "ok"]+=1
        if str(r).startswith("unread"): c[r[:50]]+=1
        elif r and not isinstance(r,str): print(n,r[:4],flush=True)
    print(dict(c))
