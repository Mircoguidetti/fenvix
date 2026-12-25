import sys,random,tempfile,shutil,os
sys.path[:0]=["/tmp/rev_g12p12_c/repo/lab/rtl-fpga/traduttore-radice/front","/tmp/rev_g12p12_c/tools"]; sys.setrecursionlimit(20000)
import tree,netlist,check,gens
best=[]
for k in range(int(sys.argv[2]),int(sys.argv[2])+int(sys.argv[3])):
    n=f"{sys.argv[1]}_{k}"; f=f"/tmp/rev_g12p12_c/tmp/{n}.sv"; s=getattr(gens,sys.argv[1])(n,random.Random(f"{sys.argv[1]}{k}")); open(f,"w").write(s); d=tempfile.mkdtemp()
    try:
        tree.verilator([f],n,d,passes=("V3LinkWith","V3Active","V3Sched","V3Cast")); t=tree.load(d,([f],n,())); netlist.translate(t,{"clk":(2,0)},lambda: tree.divisions([f],n)); 
    except tree.Stop as e:
        if sys.argv[4] in str(e): best.append((len(s.split("\n")),len(s),n,str(e)))
    except tree.NoReference: pass
    shutil.rmtree(d); os.remove(f)
best.sort(); print(len(best)); print(best[:4]); n=best[0][2]; print(getattr(gens,sys.argv[1])(n,random.Random(f"{sys.argv[1]}{n.split('_')[-1]}")))
