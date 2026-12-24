# the translation is made wrong on purpose (one bit of the constant of `hit`), then the judge is asked, as if the translator had this defect
import sys,os
F=sys.argv[1]; sys.path.insert(0,F)
import check,netlist,bench
old=netlist.translate
def bad(*a,**k):
    f,n=old(*a,**k)
    for i,(op,w,args,nums) in list(f.nodi.items()):
        if op=='const' and nums and nums[0]==0x12345678: f.nodi[i]=(op,w,args,[0x12345679])
    return f,n
sys.path.append(os.environ['W']); import dbg; dbg.patch(bench)
if len(sys.argv)>4: netlist.translate=bad
print(check.judge([os.path.abspath(sys.argv[2])],sys.argv[3],['rst'],'clk=2'))
