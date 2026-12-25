"""time and memory of the new translator on one chip: python3 -I size_new.py FRONT FILES.f TOP CLOCK DEFINES OUT"""
import sys,os,time,resource,threading
sys.path.insert(0,sys.argv[1]); sys.setrecursionlimit(1000000); threading.stack_size(1<<30)
import cost
def go():
    t=time.time()
    try:
        r=cost.new([x for x in open(sys.argv[2]).read().split()],sys.argv[3],sys.argv[4],[d for d in sys.argv[5].split('|') if d])
        print('translated:',len(r.nodi),'operations',len(r.regs),'registers',len(r.mems),'memories')
    except BaseException as e: print('stopped:',type(e).__name__,str(e)[:600])
    print(f'{time.time()-t:.0f} s')
t=threading.Thread(target=go); t.start(); t.join()
for w,n in ((resource.RUSAGE_SELF,'translator'),(resource.RUSAGE_CHILDREN,'Verilator')): print(n,'%.2f GB'%(resource.getrusage(w).ru_maxrss/1e6))
