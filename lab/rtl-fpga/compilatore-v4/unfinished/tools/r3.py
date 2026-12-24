import sys,re; sys.path.insert(0,'/home/claude/fenvix/lab/rtl-fpga/compilatore-v4')
import coverage_check as V
P=V.P; P.tempi.libreria(); P.veloce.libreria()
def new(module):
    for n in V.golden.FOUND: yield 'golden '+n,lambda n=n:V.golden.check([n])
    if module=='controlla4': yield 'errors',V.fast_errors; return
    for name,f in (('library',P.library_from_nothing),('comando',P.riga_di_comando),('opzioni',P.opzioni),('disco 12',lambda:P.disco_uno(12)),('riparto 238',lambda:P.riparto_uno(238)),('moves',P.moves)): yield name,f
V._tests=new
listed=V.read_mutants(); jobs={f'{m} | {n}':(m,k) for m in V.MODULES for k,n in enumerate(V.mutations(m)) if f'{m} | {n}' in listed}
name={a:n for n,a in jobs.items()}
for m in V.MODULES: print('clean',m,V.try_mutant((m,-1))[0] if 0 else '')
for a,(seen,t) in V.PR.in_processi(V._alone,list(jobs.values())+[(m,-1) for m in V.MODULES],4):
    if seen or a[1]==-1: print(f'SEEN {seen} : {name.get(a,a)}',flush=True)
print('END')
