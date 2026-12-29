"""the judge on a translator that makes x / -1 (32 bits, with a sign) with 0 - x, as the standard says: Verilator gives 0 for the smallest number"""
import sys, os
FR='/tmp/rev_g36_a/repo/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0, FR); sys.setrecursionlimit(20000)
import check, graph
real=graph.Graph.op
def op(self,o,w,args,numbers=()):
    if o=="divs" and w==32 and self.value(args[1])==0xffffffff:
        return real(self,'sub',32,[self.const(0,32),args[0]])
    return real(self,o,w,args,numbers)
graph.Graph.op=op
if len(sys.argv)>3: check.bench.random_value=lambda r,w: r.choice((0,0,1<<w-1))
f,top=sys.argv[1].rsplit(':',1); print(check.judge([os.path.abspath(f)],top,None,sys.argv[2]))
