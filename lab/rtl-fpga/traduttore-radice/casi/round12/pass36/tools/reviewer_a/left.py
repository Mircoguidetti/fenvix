"""left.py COUNT SEED PART/PARTS | FILE:TOP...: registers of the netlist (and outputs) that proof.py never compares, where it says "proved for all the states" """
import sys, os, random, tempfile, shutil, signal, time
FR='/tmp/rev_g36_a/repo/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0, FR); sys.setrecursionlimit(20000)
import check, netlist, proof, tree, bench
from known import FOLDER, LIST
last=[None]; init=proof.Model.__init__
def mine(self,*a): init(self,*a); last[0]=self
proof.Model.__init__=mine
if ':' in sys.argv[1]: rows=[(f.rsplit(':',1)[0].split(','),f.rsplit(':',1)[1],'') for f in sys.argv[1:]]
else:
    known=[x.split('\t') for x in open(LIST).read().splitlines() if x[0]!='#']; known=[x for x in known if x[5]=='same' and not x[4]]
    p,q=map(int,sys.argv[3].split('/')); rows=[([os.path.join(FOLDER,f) for f in x[0].split(',')],x[1],x[3]) for x in random.Random(int(sys.argv[2])).sample(known,int(sys.argv[1]))][p::q]
def late(*_): raise TimeoutError
signal.signal(signal.SIGALRM,late); tot={}
for files,top,clock in rows:
    folder=tempfile.mkdtemp(prefix='left_'); signal.alarm(60)
    try:
        tree.verilator(files,top,folder); t=tree.load(folder,(files,top,())); found,_=netlist.clocks_of(t); given=check.clocks(clock) if clock else check.periods(found)[0]
        fnx,net=netlist.translate(t,given,lambda: tree.divisions(files,top),False,True); last[0]=None; s=time.time(); p=proof.Proof(net,fnx,folder,{net.port(n):x for n,x in given.items()}); s=time.time()-s
        said=p.said(); out=[net.names[v] for v,_ in net.state_ids if last[0] and net.names[v] not in last[0].names]; dead=[net.names[v] for v,k in net.state_ids if (v,k) not in net.live]
        nl=[net.names[v] for v in net.registers if v not in {x for x,_ in net.live} and v not in net.memory_ids]
        k='proved' if 'all the states' in said else 'not' if said else 'empty'; tot[k]=tot.get(k,0)+1
        if out or dead or nl or k!='proved' or s>10: print(os.path.basename(files[0]),top,said[:150],'| unnamed',sorted(set(out))[:5],'| state not live',sorted(set(dead))[:5],'| constant regs',nl[:5],round(s,1),flush=True)
    except Exception as e: print(os.path.basename(files[0]),top,type(e).__name__,str(e)[:100],flush=True)
    finally: signal.alarm(0); shutil.rmtree(folder,ignore_errors=True)
print(tot)
