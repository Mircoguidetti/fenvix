import sys,os; sys.path.insert(0,os.environ.get("FR") or '/tmp/rev_g12p12_c/repo/lab/rtl-fpga/traduttore-radice/front'); import check
check.SAY=lambda r: print("   SAY",r[0],"|",r[1][:130],flush=True)
for x in sys.argv[1:]:
    top=os.path.basename(x)[:-3]; print(x)
    r=check.judge([x],top,[], "clk=2"); print("   =>",r[0],r[1][:300],flush=True)
