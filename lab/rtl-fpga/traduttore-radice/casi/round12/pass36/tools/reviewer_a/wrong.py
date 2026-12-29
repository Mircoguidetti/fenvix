"""wrong.py FILE:TOP CLOCK 'python on f, net' : the judge on a translator that makes this mistake (translate is wrapped: the judge gets nothing of the right circuit)"""
import sys, os
FR='/tmp/rev_g36_a/repo/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0, FR); sys.setrecursionlimit(20000)
import check, netlist
file,top=sys.argv[1].rsplit(':',1); clk=None if sys.argv[2]=='-' else sys.argv[2]; real=netlist.translate
def translate(*a,**k):
    f,net=real(*a,**k); exec(sys.argv[3],{'f':f,'net':net}); return f,net
netlist.translate=translate
print(check.judge([os.path.abspath(file)],top,None,clk))
