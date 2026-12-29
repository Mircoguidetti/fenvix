"""the judge on a translator that makes the divisions with a sign of 32 bits with 33 (what the standard says, not what Verilator does)"""
import sys, os
FR='/tmp/rev_g36_a/repo/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0, FR); sys.setrecursionlimit(20000)
import check, graph
real=graph.Graph.op
def op(self,o,w,args,numbers=()):
    if o=='divs' and w==32:
        s=lambda x: real(self,'concat',33,[self.extract(x,31,1),x]); return self.extract(real(self,'divs',33,[s(a) for a in args],numbers),0,32)
    return real(self,o,w,args,numbers)
graph.Graph.op=op
f,top=sys.argv[1].rsplit(':',1); print(check.judge([os.path.abspath(f)],top,None,sys.argv[2]))
