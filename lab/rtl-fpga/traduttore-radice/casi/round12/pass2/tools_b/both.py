"""python3 -I both.py FILE... : runs my judge (jd) and check.py on each file (first line: //clk TOP CLOCKS)"""
import sys,os,subprocess,re,time
from concurrent.futures import ThreadPoolExecutor
T="/tmp/rev_g12p2_b/tools"; F="/tmp/rev_g12p2_b/repo/lab/rtl-fpga/traduttore-radice/front"
def one(f):
    _,top,ck=open(f).readline().split()[:3]
    t=time.time()
    a=subprocess.run(["python3","-I",T+"/jd.py",f,top,ck,"300"],capture_output=True,text=True); t1=time.time()-t
    try: b=subprocess.run(["python3","-I",F+"/check.py",f,top,"-",*([ck] if ck not in("-","auto") else [])],capture_output=True,text=True,timeout=240).stdout+""
    except subprocess.TimeoutExpired: b=" TIMEOUT240"
    return f"{os.path.basename(f)} [{t1:.0f}s/{time.time()-t:.0f}s]\n   JD  {(a.stdout or a.stderr[-300:]).strip()[:600]}\n   CHK {b.strip().partition(' ')[2][:700]}"
with ThreadPoolExecutor(2) as ex:
    for x in ex.map(one,sys.argv[1:]): print(x,flush=True)
