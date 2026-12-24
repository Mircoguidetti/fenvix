import sys,importlib.util,random,os
sys.path.insert(0,"/tmp/rev_g12p2_b/tools"); import jd,tree,netlist,re,tempfile,shutil
gen,a,b,pat=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),sys.argv[4]
sp=importlib.util.spec_from_file_location("gen",f"/tmp/rev_g12p2_b/tools/{gen}.py"); g=importlib.util.module_from_spec(sp); sp.loader.exec_module(g)
k=0
for s in range(a,b):
    t,ck=g.make(random.Random(s),f"c{s}"); f=f"/tmp/rev_g12p2_b/tmp/c{s}.sv"; open(f,"w").write(f"//clk c{s} "+",".join(f"{n}={p}@{q}" for n,(p,q) in ck.items())+"\n"+t); d=tempfile.mkdtemp()
    try: tree.verilator([f],f"c{s}",d); netlist.translate(tree.load(d),ck,lambda: tree.divisions([f],f"c{s}"))
    except tree.Stop as e:
        if re.search(pat,str(e)): print(f,e); k+=1
    except tree.NoReference: pass
    finally: shutil.rmtree(d)
    if k>=4: break
