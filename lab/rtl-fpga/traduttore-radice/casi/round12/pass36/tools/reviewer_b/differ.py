"""differ.py GENERATOR FIRST LAST: right translations that the proof says are different, or cannot read"""
import os,sys,tempfile,shutil,random,collections
sys.path.insert(0,os.environ["FR"]); sys.path.insert(0,"/tmp/rev_g36_b/tools"); sys.setrecursionlimit(20000)
import tree as T, netlist, check, proof, fuzz
k=sys.argv[1]; c=collections.Counter()
for s in range(int(sys.argv[2]),int(sys.argv[3])):
    n=f"case_{s}"; txt=__import__(k).make(n,random.Random(s)) if k in("ai","sv2","ai2") else fuzz.circuit(s,k)[2]; f=f"/tmp/rev_g36_b/tmp/{k}_{s}.sv"; open(f,"w").write(txt); clk=txt.partition("\n")[0][4:].split(" ")[0] if txt.startswith("//C ") else None; d=tempfile.mkdtemp(); keep=False
    try:
        T.verilator([f],n,d); t=T.load(d,([f],n,())); g=check.clocks(clk) if clk else check.periods(netlist.clocks_of(t)[0])[0]; fnx,net=netlist.translate(t,g,lambda:T.divisions([f],n),False,True)
        p=proof.Proof(net,fnx,d,{net.port(x):y for x,y in g.items()})
        if p.reason: c["unread: "+p.reason[:50]]+=1
        elif p.differ: c["differ"]+=1; keep=True; print(k,s,{a:(hex(x),hex(y)) for a,(x,y) in list(p.differ.items())[:4]},[x[:60] for x in net.notes()][:4],flush=True)
        elif p.open: c["open"]+=1
        else: c["proved"]+=1
    except (T.Stop,T.NoReference,RecursionError): c["stop"]+=1
    except Exception as e: c["broken "+repr(e)[:80]]+=1; keep=True
    finally: shutil.rmtree(d,ignore_errors=True); keep or os.remove(f)
print(k,dict(c))
