import sys, os, random, tempfile, collections, shutil; sys.path.insert(0,"/tmp/rev_g11_a"); import mine
sys.path.insert(0, mine.R + "traduttore-radice/front"); import fuzz, tree, netlist
c=collections.Counter(); kinds=sys.argv[1].split(","); n=int(sys.argv[2])
for k in kinds:
    for s in range(n):
        kk,name,text=fuzz.circuit(990000000+s,k); d=tempfile.mkdtemp(dir=mine.W); f=d+"/x.sv"; open(f,"w").write(text)
        try: tree.verilator([f],name,d); t=tree.load(d); cl,rs=netlist.clocks_of(t); c[k, "reset as clock" if "rst_n" in cl else "ok"]+=1; c[k,"others as clocks: "+",".join(sorted(cl-{"clk","clk2","clk3","rst_n"}))]+= bool(cl-{"clk","clk2","clk3","rst_n"})
        except (tree.Stop,tree.NoReference) as e: c[k,"stop"]+=1
        shutil.rmtree(d)
for k,v in sorted(c.items()):
    if v: print(k,v)
