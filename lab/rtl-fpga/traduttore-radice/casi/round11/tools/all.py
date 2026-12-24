"""all.py DIR: every top of every file in DIR, clocks found alone; outcome"""
import sys,glob,re,os; F='/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0,F)
import check; from concurrent.futures import ThreadPoolExecutor
J=[]
for f in sys.argv[1:]:
    ms=re.findall(r'^\s*module\s+(\S+?)\s*[(#;]',open(f).read(),re.M)
    base=os.path.splitext(os.path.basename(f))[0]; J.append((f, base if base in ms else ms[-1]))
with ThreadPoolExecutor(3) as p:
    for (f,t),r in zip(J,p.map(lambda x: check.apart(120,[x[0]],x[1]),J)): print(os.path.basename(f),t,r[0],'|',r[1][:260],r[2],flush=True)
