import sys; sys.path.insert(0,'/home/claude/fenvix/lab/rtl-fpga/compilatore-v4')
import coverage_check as V
V.P.tempi.libreria(); V.P.veloce.libreria()
L=set(open('/tmp/todo2.txt').read().split('\n'))
w=V.reasons(4,[m for m in V.MODULES if any(x.startswith(m+' | ') for x in L)],lambda *b:print(*b,flush=True),{x:'x' for x in L})
print('\n'.join(w+['END']))
