"""many.py FILE : modules separated by lines '//# NAME [clk]'; judges each one, two at a time"""
import sys, os, re
FR='/tmp/rev_g36_a/repo/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0, FR)
import check
from concurrent.futures import ThreadPoolExecutor
txt=open(sys.argv[1]).read(); out=os.path.splitext(sys.argv[1])[0]; os.makedirs(out,exist_ok=True); jobs=[]
for part in re.split(r'^//# ',txt,flags=re.M)[1:]:
    head,body=part.split('\n',1); name=head.split()[0]; clk=(head.split()+[None])[1]; f=f'{out}/{name}.sv'; open(f,'w').write(body); jobs.append((name,f,clk))
def go(j):
    n,f,c=j; o,d,s=check.apart(100,[f],n,None,c); return n,o,s,d
v='-v' in sys.argv
with ThreadPoolExecutor(2) as p:
    for n,o,s,d in p.map(go,jobs):
        m=re.search(r'NOTE.*',d); print(n,o,s,(d if v or o not in('same','two answers') else re.sub(r'.*?(NOT PROVED[^;]*|proved for all).*',r'\1',d)[:90]+' '+(m[0][:300] if m else ''))[:420],flush=True)
