import sys; sys.path.insert(0,'/home/claude/fenvix/lab/rtl-fpga/compilatore-v4')
import coverage_check as K
K.P.tempi.libreria();K.P.veloce.libreria()
w=[l.strip() for l in open('/tmp/m-dividi4.log') if l.startswith('NOT SEEN')]
w=[x.split('NOT SEEN: ')[1] for x in w]
m={f'dividi4 | {n}':k for k,n in enumerate(K.mutations('dividi4'))}
for a,r in K.PR.in_processi(K._alone,[('dividi4',m[x]) for x in w],4): print(r,[x for x in w if m[x]==a[1]])
