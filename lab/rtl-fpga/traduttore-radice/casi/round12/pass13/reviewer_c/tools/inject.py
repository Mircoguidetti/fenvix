"""python3 -I inject.py LIMIT FILES...: adds a process that Verilator loses to each circuit, translates it and asks for the notes: anything raised by notes() is a crash of the judge and of the user of the translator"""
import sys, os, re, time, traceback, collections; F="/tmp/rev_g13_c/repo/lab/rtl-fpga/traduttore-radice/front"; sys.path.insert(0,F)
import tempfile, tree, netlist, check, shutil, resource
resource.setrlimit(resource.RLIMIT_AS,(2<<30,2<<30)); end=time.time()+int(sys.argv[1]); n=collections.Counter()
for p in sys.argv[2:]:
    if time.time()>end: print("time"); break
    s=open(p).read(); tops=re.findall(r"^\s*module\s+(\w+)",s,re.M)
    if not tops or os.path.getsize(p)>6000: continue
    top=os.path.basename(p)[:-3]; top=top if top in tops else tops[-1]; k=s.rfind("endmodule")
    if s.rfind("module "+top)<0: continue
    if tops[-1]!=top: n["skip"]+=1; continue
    s=s[:k]+"\n wire zz_off = 0; wire zz_hi = ~zz_off; logic zz_x; always @(posedge zz_hi) zz_x <= 1;\n"+s[k:]
    d=tempfile.mkdtemp(); f=d+"/"+top+".sv"; open(f,"w").write(s)
    try:
        try: tree.verilator([f],top,d); t=tree.load(d,([f],top,())); c=check.periods(netlist.clocks_of(t)[0])[0]; fnx,x=netlist.translate(t,c)
        except (tree.Stop,tree.NoReference,RecursionError) as e: n["stop"]+=1; continue
        except Exception as e: n["other"]+=1; print("T",p,repr(e)[:150],flush=True); continue
        try: notes=x.notes(); n["ok"]+=1; n["noted"]+=any("with -O0, because" in y for y in notes)
        except Exception as e: n["CRASH"]+=1; print("CRASH",p,repr(e)[:200],flush=True)
    finally: shutil.rmtree(d,ignore_errors=True)
print(dict(n))
