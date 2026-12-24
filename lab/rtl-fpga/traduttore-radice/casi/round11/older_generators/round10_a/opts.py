import sys,os
sys.path.insert(0,'/tmp/rev_g10_a/work')
import mybench,re
mybench.runtime(); B=['--x-assign','0','--x-initial','0']
SETS={'cliente -O3':B,'cliente senza opzioni':[],'cliente -O0':B+['-O0'],'pubblico (riferimento)':B+['--public-flat-rw','-fno-life-post','--no-assert'],'pubblico -O0':B+['--public-flat-rw','-fno-life-post','--no-assert','-O0'],'non pubblico no-life-post':B+['-fno-life-post','--no-assert']}
for f in sys.argv[1:]:
    t=open(f).read(); top=re.findall(r'^\s*module\s+(\w+)',t,re.M)[-1]
    for n,o in SETS.items(): print(os.path.basename(f),'|',n,'|',*mybench.apart(f,top,opts=o,ticks=1000,seeds=3))
