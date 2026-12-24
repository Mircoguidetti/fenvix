import sys
F='/tmp/rev_g10_a/repo/lab/rtl-fpga/traduttore-radice/front'; sys.path[:0]=[F]
import fuzz
for s,k in ((7004673,'clocks'),(7040449,'order'),(7004411,'chain'),(7205363,'chain'),(7000100,'chain'),(7024454,'chain'),(7119606,'order'),(7038215,'chain')):
    r=fuzz.circuit(s,k); t=r if isinstance(r,str) else next(x for x in r if isinstance(x,str) and 'module' in x)
    open(f'r2/case_{s}.sv','w').write(t); print(s,len(t))
