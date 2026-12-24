"""riduce un file per righe finche' l'esito resta quello: reduce.py FILE TOP ESITO [mine|theirs] [REGEX]"""
import sys,re,os
sys.path.insert(0,'/tmp/rev_g10_a/work')
import mybench,check,time
f,top,want=sys.argv[1:4]; which=sys.argv[4] if len(sys.argv)>4 else 'theirs'; rx=sys.argv[5] if len(sys.argv)>5 else ''
lines=open(f).read().split('\n'); tmp=f'/tmp/rev_g10_a/work/red_{os.getpid()}.sv'; t0=time.time()
mybench.runtime()
def ok(ls):
    open(tmp,'w').write('\n'.join(ls))
    x=check.apart(60,[tmp],top) if which=='theirs' else mybench.apart(tmp,top)
    return x[0]==want and re.search(rx,x[1]) is not None
assert ok(lines); n=len(lines)//2
while n and time.time()-t0<float(os.environ.get('LIM','100')):
    i=0
    while i<len(lines) and time.time()-t0<float(os.environ.get('LIM','100')):
        c=lines[:i]+lines[i+n:]
        if ok(c): lines=c
        else: i+=n
    n=n//2
print('\n'.join(lines)); os.unlink(tmp)
