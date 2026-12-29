"""confirm.py MUTATION FILE "a=1,b=2;a=0;..."   the wrong translation next to the C++ of Verilator with these inputs, one group for each tick"""
import os,sys,tempfile
sys.path.insert(0,"/tmp/rev_g36_b/tools"); sys.path.insert(0,os.environ["FR"]); sys.setrecursionlimit(20000)
import mutate,bench,check,netlist,solver,tree as T
m,_,a=sys.argv[1].partition(":"); m!="none" and mutate.M[m](a)
f=sys.argv[2]; n=os.path.basename(f)[:-3]; d=tempfile.mkdtemp(); T.verilator([f],n,d); t=T.load(d,([f],n,())); g=check.periods(netlist.clocks_of(t)[0])[0]
fnx,net=netlist.translate(t,g,lambda:T.divisions([f],n),False,True); ref=bench.Reference(d,net,fnx,{net.port(x):y for x,y in g.items()},check.CACHE); ref.start(); ours=bench.Side(ref,net,fnx,False); last=-1
for k,s in enumerate(sys.argv[3].split(";")):
    x={**{q:ref.now[q] for q in ref.now},**{p.split("=")[0].strip():int(p.split("=")[1],0) for p in s.split(",") if p.strip()}}; x={q:v for q,v in x.items() if q not in ref.clocks}
    if ours.v2:
        tk=ours.v2.i.tick_reale()
        for u in range(last+1,tk): ref.send(**{c:bench.level(p,q,u) for c,(p,q) in ref.clocks.items()})
        ref.send(**x); mine=ours.outputs(x); theirs=ref.read_outputs(); ours.v2.i.fronte(); ref.send(**{c:bench.level(p,q,tk) for c,(p,q) in ref.clocks.items()}); last=tk
    else: ref.send(**{c:0 for c in ref.clocks}); ref.send(**x); ref.send(**{c:1 for c in ref.clocks}); mine=ours.outputs(x); theirs=ref.read_outputs()
    print("tick",k,{q:hex(v) for q,v in x.items()},"| ours",{q:hex(mine[q]) for q in theirs},"Verilator",{q:hex(v) for q,v in theirs.items()},"<-- DIFFERENT" if any(mine[q]!=v for q,v in theirs.items()) else "")
