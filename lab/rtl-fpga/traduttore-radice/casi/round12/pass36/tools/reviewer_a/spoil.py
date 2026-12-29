"""spoil.py FILE:TOP CLOCK 'python on f' : the judge on a translation with my mistake. f = the circuit"""
import sys, tempfile, os
FR='/tmp/rev_g36_a/repo/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0, FR); sys.setrecursionlimit(20000)
import check
file,top=sys.argv[1].rsplit(':',1); clk=None if sys.argv[2]=='-' else sys.argv[2]
def spoil(f):
    if sys.argv[3]=='show':
        for i,d in f.regs.items(): print('reg',i,d,f.dom_reg[i],f.areset.get(i),file=sys.stderr)
        for i,n in f.nodi.items(): print(i,n,file=sys.stderr)
        for i,m in f.mems.items(): print('mem',i,m,f.dom_memw.get(i),file=sys.stderr)
        print(f.uscite,file=sys.stderr)
        return 'show'
    exec(sys.argv[3],{'f':f}); return 'mine'
print(check.judge([os.path.abspath(file)],top,None,clk,spoil=spoil if sys.argv[3] else None))
