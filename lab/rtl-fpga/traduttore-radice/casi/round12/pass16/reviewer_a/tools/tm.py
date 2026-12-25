"""tm.py LIMIT FILE TOP : cpu seconds of verilator+tree, translation, notes"""
import sys,os,time,tempfile,resource,signal,traceback
sys.path.insert(0,os.environ["F"]); sys.setrecursionlimit(20000)
import tree,netlist,check
resource.setrlimit(resource.RLIMIT_AS,(3<<30,3<<30))
def h(*_): traceback.print_stack(limit=-6); print("TIMEOUT"); os._exit(1)
signal.signal(signal.SIGALRM,h); signal.alarm(int(sys.argv[1]))
f,top=sys.argv[2:4]; d=tempfile.mkdtemp(); tree.verilator([f],top,d); t=tree.load(d,([f],top,())); t.doubts(); s=time.process_time()
_,net=netlist.translate(t,check.periods(netlist.clocks_of(t)[0])[0],None,False,True); m=time.process_time(); print("translation %.1f"%(m-s),flush=True); n=net.notes(); print("notes %.1f"%(time.process_time()-m)); print("\n".join(x[:150] for x in n))
