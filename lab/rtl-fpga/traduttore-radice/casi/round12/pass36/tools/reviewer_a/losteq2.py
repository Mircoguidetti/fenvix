"""the judge on a translator that loses, in the logic of a latch enable, every comparison between two things that change (always 0)"""
import sys, os
FR='/tmp/rev_g36_a/repo/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0, FR); sys.setrecursionlimit(20000)
import check, graph
real=graph.Graph.op
def op(self,o,w,args,numbers=()):
    if o=='eq' and all(self.value(a) is None for a in args) and self.width(args[0])==32: return self.const(0,1)
    return real(self,o,w,args,numbers)
graph.Graph.op=op
if len(sys.argv)>3: check.bench.random_value=lambda r,w: r.randrange(4)&(1<<w)-1
f,top=sys.argv[1].rsplit(':',1); print(check.judge([os.path.abspath(f)],top,None,sys.argv[2] if sys.argv[2]!='-' else None))
