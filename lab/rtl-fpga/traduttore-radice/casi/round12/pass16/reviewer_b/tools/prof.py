import sys,os; sys.path.insert(0,"/tmp/rev_g16_b/tools"); sys.path.insert(0,os.environ["FRONT"])
import sc,cProfile,pstats,time,tempfile,tree,netlist,check
k,n=sys.argv[1],int(sys.argv[2]); d=tempfile.mkdtemp(); p=d+"/t.sv"; open(p,"w").write(sc.F[k][1](n)); os.mkdir(d+"/v"); a=time.time(); tree.verilator([p],"t",d+"/v"); print("verilator",time.time()-a,flush=True); t=tree.load(d+"/v",([p],"t",())); a=time.time(); t.doubts(); print("doubts",time.time()-a,flush=True)
import signal
def al(*_): raise KeyboardInterrupt
signal.signal(signal.SIGALRM,al); signal.alarm(60); q=cProfile.Profile(); a=time.time()
try: q.enable(); netlist.translate(t,check.periods(netlist.clocks_of(t)[0])[0],None,False,True)
except KeyboardInterrupt: print("cut")
q.disable(); print("translate",time.time()-a); pstats.Stats(q).sort_stats("cumtime").print_stats(22)
