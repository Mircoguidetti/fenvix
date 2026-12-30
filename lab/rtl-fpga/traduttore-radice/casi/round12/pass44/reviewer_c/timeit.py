import sys,os,re,time,tempfile,shutil,resource,signal
FR='/tmp/rev_g44_c/repo/lab/rtl-fpga/traduttore-radice/front'
sys.path.insert(0,os.environ.get("FRX",FR)); sys.setrecursionlimit(20000)
import check,netlist,tree
path,top=sys.argv[1:3]; subs=sys.argv[3:]
resource.setrlimit(resource.RLIMIT_AS,(4<<30,4<<30)); signal.alarm(int(os.environ.get("LIM","95")))
s=open(path).read()
for x in subs:
    k,v=x.split("="); s,n=re.subn(rf"(\b{k}\s*=\s*)\d+",rf"\g<1>{v}",s); assert n,k
d=tempfile.mkdtemp(prefix="ti_"); f=d+"/t.sv"; open(f,"w").write(s); os.mkdir(d+"/v")
try:
    a=time.process_time(); tree.verilator([f],top,d+"/v"); t=tree.load(d+"/v",([f],top,())); b=time.process_time(); t.doubts(); b2=time.process_time()
    try:
        c,_=netlist.clocks_of(t); _,net=netlist.translate(t,check.periods(c)[0],None,False,True); e=time.process_time(); r=net.remarks(); g=time.process_time()
        print(top,subs,f"lines {s.count(chr(10))} read {b-a:.1f}+{b2-b:.1f} translate {e-b2:.1f} notes {g-e:.1f} MB {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss>>10}", len(net.g.nodes),"nodes;", " | ".join(x[0][:150] for x in r))
    except tree.Stop as x: print(top,subs,"STOP",x,f"{time.process_time()-b2:.1f}")
finally: shutil.rmtree(d,ignore_errors=True)
