"""costs.py PART/PARTS JOBS : FNX-W instructions of today's converter and of the new one on the public files that both translate"""
import sys,os,re,tempfile
sys.path.insert(0,'/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front'); sys.setrecursionlimit(20000)
from concurrent.futures import ProcessPoolExecutor
import cost,check,netlist,tree,abbassa,shutil
from legalizza import legalizza
L='/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/raccolte/esiti/prova-piccola-oggi.tsv'
def one(r):
    f='/tmp/racc/'+r[0]; top=r[1]
    try:
        d=tempfile.mkdtemp(prefix='cost_')
        try: tree.verilator([f],top,d,()); t=tree.load(d); ck,rs=netlist.clocks_of(t); given=check.periods(ck)[0]; new=netlist.translate(t,given,lambda:tree.divisions([f],top,()))[0]
        finally: shutil.rmtree(d)
        c=','.join(f'{n}={p}@{q}' for n,(p,q) in given.items()); 
        old=None
        import converti; text,_=converti.mlir_da_verilog([f],top,[]); old=converti.converti_testo(text,'verilog'); old=old[0] if isinstance(old,tuple) else old
        a=len(legalizza(old).istr); b=len(legalizza(abbassa.abbassa(new)[0] if new.regs or new.mems else new).istr); return r[0],top,a,b,len(old.regs),len(new.regs),c
    except BaseException as e: return r[0],top,None,str(e)[:80],0,0,''
if __name__=='__main__':
    p,n=map(int,sys.argv[1].split('/')); R=[l.rstrip('\n').split('\t') for l in open(L) if not l.startswith('#')]; R=[r for r in R if r[2].startswith(sys.argv[3])][p::n]
    with ProcessPoolExecutor(int(sys.argv[2])) as e:
        res=list(e.map(one,R))
    for x in res: print(*x,sep='\t')
