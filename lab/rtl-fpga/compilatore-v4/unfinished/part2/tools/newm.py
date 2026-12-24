"""mutants of the lines that the second part added or changed, plus the whole new modules. usage: newm.py PROCESSES [first-of N]"""
import sys, ast, random, collections, time
sys.path.insert(0,'/tmp/p2/compilatore-v4')
import coverage_check as V, prove as P, processi as PR
P.tempi.libreria(); P.veloce.libreria()
OLD='/home/claude/fenvix/lab/rtl-fpga/compilatore-v4/'
todo=[]
for m in ('batches','check_batches','compila4','tempi','registri4'):
    now=V.mutations(m)
    old=set()
    if m not in ('batches','check_batches'):
        x=V.Mutant(); x.visit(ast.parse(open(OLD+m+'.py').read())); old=set(x.names)
    todo+=[(m,k,n) for k,n in enumerate(now) if n not in old]
print(collections.Counter(m for m,*_ in todo),flush=True)
if len(sys.argv)>2: todo=[t for t in todo if t[0] in sys.argv[2:]]
for m in sorted({t[0] for t in todo}):
    r=V._alone((m,-1))
    print(m,'without changes:',r,flush=True)
    if r[0]: sys.exit(1)
random.Random(0).shuffle(todo); name={(m,k):n for m,k,n in todo}
listed=V.read_mutants(); c=collections.Counter()
for i,(a,(seen,sec)) in enumerate(PR.in_processi(V._alone,[t[:2] for t in todo],int(sys.argv[1]))):
    c[seen.split(' (')[0] if seen else 'nobody']+=1
    if not seen: print('NOT SEEN:',a[0],'|',name[a],flush=True)
    if i%100==99: print(i+1,'of',len(todo),time.strftime('%H:%M:%S'),flush=True)
print(dict(c),'END')
