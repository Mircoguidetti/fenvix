"""ttime.py FILE...: seconds of Verilator (one run, tree), of the translation, and of the notes (one circuit each)"""
import sys,os,time,tempfile,shutil; sys.path.insert(0,os.environ.get("FR") or '/tmp/rev_g12p12_c/repo/lab/rtl-fpga/traduttore-radice/front'); sys.setrecursionlimit(20000); import tree, netlist, check
for x in sys.argv[1:]:
    top=os.path.basename(x)[:-3]; d=tempfile.mkdtemp(); t0=time.time(); tree.verilator([x],top,d); t=tree.load(d,([x],top,())); t1=time.time()
    try: fnx,net=netlist.translate(t,check.periods(netlist.clocks_of(t)[0])[0], lambda: tree.divisions([x],top,())); t2=time.time(); n=net.notes(); t3=time.time(); print(top,f"verilator {t1-t0:.1f} translate {t2-t1:.1f} notes {t3-t2:.1f}",len(fnx.regs),"regs",[y[:90] for y in n],flush=True)
    except tree.Stop as e: print(top,"STOP",e,f"{time.time()-t1:.1f}",flush=True)
    shutil.rmtree(d)
