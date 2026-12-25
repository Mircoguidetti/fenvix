import sys,os; sys.path.insert(0,'/tmp/rev_g12p12_c/repo/lab/rtl-fpga/traduttore-radice/front'); import check,bench,faulthandler; faulthandler.enable()
check.SAY=lambda r: print("   SAY",r[0],"|",r[1][:200],flush=True); real=check.tree.verilator
def v(files,top,folder,defines=(),options=(),*a,**k): print("   verilator",options,a,k,flush=True); return real(files,top,folder,defines,options,*a,**k)
check.tree.verilator=v
r=check.judge([sys.argv[1]],sys.argv[2]); print("   =>",r[0],r[1][:500],flush=True)
