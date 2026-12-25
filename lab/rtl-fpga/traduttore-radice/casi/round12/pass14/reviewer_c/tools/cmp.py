"""cmp.py GEN COUNT SEED : new and old translation of the same tree; prints what changes"""
import sys, importlib, random, os, tempfile, shutil, subprocess, json, time
R="/tmp/rev_g14_c/"; which=sys.argv[1]
F=R+("repo" if which=="new" else "old")+"/lab/rtl-fpga/traduttore-radice/front"; sys.path.insert(0,F); sys.path.insert(1,R+"tools"); sys.setrecursionlimit(20000)
import tree, netlist, check
gen,count,seed=sys.argv[2],int(sys.argv[3]),int(sys.argv[4]); out={}
if gen in ("glat2",): mk=lambda s:(f"case_{s}",importlib.import_module(gen).make(f"case_{s}",random.Random(f"{gen}{s}")))
else:
    import fuzz; mk=lambda s: fuzz.circuit(s,gen)[1:]
for s in range(seed,seed+count):
    n,t=mk(s); d=tempfile.mkdtemp(); p=d+"/x.sv"; open(p,"w").write(t); os.mkdir(d+"/v")
    try:
        tree.verilator([p],n,d+"/v"); tr=tree.load(d+"/v",([p],n,())); c=check.periods(netlist.clocks_of(tr)[0])[0]
        T=time.time(); f,net=netlist.translate(tr,c); 
        out[s]=["ok",repr((f.uscite,f.regs,f.nodi,{k:v for k,v in f.mems.items()})),sorted(net.notes()),round(time.time()-T,1)]
    except (tree.Stop,tree.NoReference,RecursionError) as e: out[s]=["stop",type(e).__name__+str(e),[],0]
    except Exception as e: out[s]=["BROKEN",repr(e),[],0]
    shutil.rmtree(d)
json.dump(out,open(R+f"tmp/{which}_{gen}_{seed}.json","w"))
