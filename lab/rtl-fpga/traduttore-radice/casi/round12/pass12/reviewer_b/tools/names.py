import sys,os,tempfile,shutil
sys.path.insert(0,"/tmp/rev_g12p12_b/repo/lab/rtl-fpga/traduttore-radice/front"); import tree,schedule
f,top=sys.argv[1:3]; d=tempfile.mkdtemp(); tree.verilator([f],top,d); s=schedule.Schedule(d); print({k:v for k,v in s.families.items()}); shutil.rmtree(d)
