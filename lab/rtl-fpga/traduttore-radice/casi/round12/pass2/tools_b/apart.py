"""python3 -I apart.py FILE : the project's own rule (check.apart, 60 s then 240 s and 6 GB)"""
import sys,os; sys.path.insert(0,"/tmp/rev_g12p2_b/repo/lab/rtl-fpga/traduttore-radice/front"); import check
for f in sys.argv[1:]: _,top,ck=open(f).readline().split(); print(os.path.basename(f),check.apart(60,[os.path.abspath(f)],top,[],ck),flush=True)
