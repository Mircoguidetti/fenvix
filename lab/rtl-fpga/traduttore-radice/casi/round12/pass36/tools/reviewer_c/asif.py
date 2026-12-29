"""asif.py RIGHT.sv WRONG.sv [TOP]: the whole judge on RIGHT, with a translator that has read WRONG instead (the same circuit with one mistake in it): what would come out if the translator made that mistake"""
import sys,os,tempfile,time
sys.path.insert(0,os.environ["FR"]); sys.setrecursionlimit(20000)
import check,netlist,tree
check.WITHOUT=True
right,wrong=map(os.path.abspath,sys.argv[1:3]); top=sys.argv[3] if len(sys.argv)>3 else "t"
d=tempfile.mkdtemp(prefix="wrong_"); tree.verilator([wrong],top,d); tw=tree.load(d,([wrong],top,()))
real=netlist.translate
def translate(t,given,div,*a,**k): return real(tw,given,lambda: tree.divisions([wrong],top,()),*a,**k)
print("right translator:",*[str(x)[:230] for x in check.judge([right],top)])
netlist.translate=translate; a=time.time()
print("WITH THE MISTAKE:",*[str(x)[:400] for x in check.judge([right],top)],f"[{time.time()-a:.0f} s]")
