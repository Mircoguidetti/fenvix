"""Banco del revisore: tocca solo le porte del modello Verilator (opzioni da cliente, nessuna variabile pubblica); la parte nostra e' il testo FNX-IR v0 eseguito da un valutatore scritto qui."""
import sys,os,re,random,subprocess,tempfile,shutil,hashlib,ctypes,glob
sys.path.insert(0,''+__import__('os').environ.get('RR','/tmp/rev_g10_a/repo')+'/lab/rtl-fpga/traduttore-radice/front')
sys.setrecursionlimit(20000)
import check,netlist,tree
import abbassa
V=os.path.join(os.environ['FNX_STRUMENTI'],'inst','bin','verilator')
ROOT=subprocess.run([V,'--getenv','VERILATOR_ROOT'],capture_output=True,text=True).stdout.strip()
INC=[f'-I{ROOT}/include',f'-I{ROOT}/include/vltstd']
FL=['-std=c++17','-fcoroutines','-O0','-fPIC','-w']
RT='/tmp/rev_g10_a/myrt'
def runtime():
    so=RT+'/librt.so'
    if not os.path.exists(so):
        os.makedirs(RT,exist_ok=True)
        open(RT+'/pre.h','w').write('#include "verilated.h"\n#include "verilated_dpi.h"\n')
        subprocess.run(['g++',*FL,*INC,'-x','c++-header',RT+'/pre.h','-o',RT+'/pre.h.gch'],check=True)
        subprocess.run(['g++',*FL,*INC,'-shared','-pthread',*(f'{ROOT}/include/{x}.cpp' for x in('verilated','verilated_dpi','verilated_threads')),'-o',so+'.tmp'],check=True); os.rename(so+'.tmp',so)
    return so
def sgn(x,w): return x-(1<<w) if x>>(w-1)&1 else x
def tdiv(a,b): q=abs(a)//abs(b); return -q if (a<0)!=(b<0) else q
class Ours:
    def __init__(s,text):
        s.ins,s.regs,s.mems,s.w,s.ops,s.next,s.memw,s.out=[],{},{},{},[],{},[],[]
        for l in text.split('\n'):
            p=l.split()
            if not p or p[0] in('fnxir','modulo','clock'): continue
            if p[0]=='in': s.ins.append((p[1],p[2])); s.w[p[1]]=int(p[3])
            elif p[0]=='reg': s.regs[p[1]]=int(p[4].lstrip('#')); s.w[p[1]]=int(p[3])
            elif p[0]=='mem': s.mems[p[1]]=[0]*int(p[4])
            elif p[0]=='next': s.next[p[1]]=p[2]
            elif p[0]=='memw': s.memw.append(p[1:])
            elif p[0]=='out': s.out.append((p[1],p[2]))
            else:
                a=[x for x in p[4:] if x[0]=='%']; n=[int(x[1:]) for x in p[4:] if x[0]=='#']; s.w[p[0]]=int(p[3]); s.ops.append((p[0],p[2],int(p[3]),a,n))
        s.st=dict(s.regs)
        body=['def f(v,M):']
        for i,op,w,a,n in s.ops:
            m=(1<<w)-1; A=[f"v['{x}']" for x in a]; W=[s.w.get(x,0) for x in a]
            if op=='const': e=str(n[0]&m)
            elif op in('and','or','xor'): e=f"{A[0]}{dict(and_='&',or_='|',xor_='^')[op+'_']}{A[1]}"
            elif op in('add','sub','mul'): e=f"({A[0]}{dict(add='+',sub='-',mul='*')[op]}{A[1]})&{m}"
            elif op in('divu','modu'): e=f"0 if {A[1]}==0 else ({A[0]}{'//' if op=='divu' else '%'}{A[1]})"
            elif op in('divs','mods'):
                body.append(f"  a=sgn({A[0]},{w});b=sgn({A[1]},{w})")
                e=f"0 if b==0 or ({w in(32,64)} and b==-1 and a==-{1<<(w-1)}) else ({'tdiv(a,b)' if op=='divs' else 'a-b*tdiv(a,b)'})&{m}"
            elif op=='shl': e=f"0 if {A[1]}>={w} else ({A[0]}<<{A[1]})&{m}"
            elif op=='shru': e=f"0 if {A[1]}>={w} else {A[0]}>>{A[1]}"
            elif op=='shrs': e=f"(sgn({A[0]},{w})>>min({A[1]},{w}))&{m}"
            elif op in('eq','ne','ult','ule','ugt','uge'): e=f"int({A[0]}{dict(eq='==',ne='!=',ult='<',ule='<=',ugt='>',uge='>=')[op]}{A[1]})"
            elif op in('slt','sle','sgt','sge'): e=f"int(sgn({A[0]},{W[0]}){dict(slt='<',sle='<=',sgt='>',sge='>=')[op]}sgn({A[1]},{W[1]}))"
            elif op=='mux': e=f"{A[1]} if {A[0]} else {A[2]}"
            elif op=='extract': e=f"({A[0]}>>{n[0]})&{m}"
            elif op=='concat':
                e,sh=[],0
                for x,wx in zip(reversed(A),reversed(W)): e.append(f"{x}<<{sh}"); sh+=wx
                e='|'.join(e)
            elif op=='repl': e=f"{A[0]}*{sum(1<<k*W[0] for k in range(w//W[0]))}"
            elif op=='memr': e=f"(M['{a[0]}'][{A[1]}] if {A[1]}<{len(s.mems[a[0]])} else 0)"
            else: raise Exception(op)
            body.append(f"  v['{i}']={e}")
        body.append('  return v'); d=dict(sgn=sgn,tdiv=tdiv); exec('\n'.join(body),d); s.f=d['f']
    def look(s,inp): s.v=s.f({**s.st,**{i:inp[n]&(1<<s.w[i])-1 for i,n in s.ins}},s.mems); return {n:s.v[x] for n,x in s.out}
    def tick(s):
        v=s.v; ws=[(m,v[a],v[d]) for m,e,a,d in s.memw if v[e]]
        s.st={r:v[x] for r,x in s.next.items()}
        for m,a,d in ws:
            if a<len(s.mems[m]): s.mems[m][a]=d
def comb_eval(fn,inp):
    from ops import OPS
    v={i:inp.get(n,0)&(1<<w)-1 for i,n,w in fn.ingressi}
    for i,(op,w,a,n) in fn.nodi.items(): v[i]=OPS[op][2](w,[fn.larghezze[x] for x in a],[v[x] for x in a],n)
    return {n:v[i] for n,i in fn.uscite}
def model(files,top,folder,opts):
    c=['--cc',*opts,'--no-timing','-Wno-fatal','-Wno-lint','-Wno-style','--top-module',top,'--prefix','Vq','-Mdir',folder,*files]
    r=subprocess.run([V,*c],capture_output=True,text=True)
    if r.returncode: raise tree.NoReference(r.stderr[:300])
    h=open(folder+'/Vq.h').read(); P=[]
    for kind,rest in re.findall(r'^\s*VL_(IN|OUT|INOUT)\w*\(\(?&(\S+?),',h,re.M): pass
    for m in re.finditer(r'^\s*VL_(IN|OUT)(8|16|64|W)?\((.*)\);',h,re.M):
        d,k,a=m.groups(); a=a.replace('(&','').replace('&','').replace(')','').replace('(','').split(',')
        arr=re.match(r'(\w+)((?:\[\d+\])*)',a[0].strip()); P.append((d,arr.group(1),abs(int(a[1])-int(a[2]))+1,arr.group(2)))
    return P
def pretty(n):
    n=re.sub(r'__(BRA|KET|DOT|PVT)__',lambda m:{'BRA':'[','KET':']','DOT':'.','PVT':''}[m.group(1)],n); return re.sub(r'__0([0-9A-Fa-f]{2})',lambda m:chr(int(m.group(1),16)),n)
class Theirs:
    def __init__(s,files,top,folder,opts):
        s.P=[(d,n,w) for d,n,w,a in model(files,top,folder,opts) if not a]
        io={}
        off=0
        code=[]; ind=[]; outd=[]
        for d,n,w in s.P:
            k=(w+31)//32; io[n]=(off,k,w)
            if w<=32: i=f't.{n}=b[{off}];'; o=f'b[{off}]=t.{n};'
            elif w<=64: i=f't.{n}=b[{off}]|(uint64_t)b[{off+1}]<<32;'; o=f'b[{off}]=t.{n};b[{off+1}]=t.{n}>>32;'
            else: i=f'for(int i=0;i<{k};i++)t.{n}[i]=b[{off}+i];'; o=f'for(int i=0;i<{k};i++)b[{off}+i]=t.{n}[i];'
            (ind if d=='IN' else outd).append(i if d=='IN' else o); off+=k
        s.io=io; s.size=off+1
        src='\n'.join(f'#include "{os.path.basename(x)}"' for x in sorted(glob.glob(folder+'/Vq*.cpp')))
        src='#include "Vq.h"\n'+src+'\nextern "C"{void*mk(){auto*c=new VerilatedContext;c->fatalOnError(false);c->assertOn(false);return new Vq{c};}\nvoid go(void*m,uint32_t*b){auto&t=*(Vq*)m;'+''.join(ind)+'t.eval();'+''.join(outd)+'}}\n'
        open(folder+'/tb.cpp','w').write(src); lib=runtime()
        r=subprocess.run(['g++',*FL,'-include',RT+'/pre.h',f'-I{folder}',*INC,'-shared',folder+'/tb.cpp',lib,f'-Wl,-rpath,{RT}','-o',folder+'/tb.so'],capture_output=True,text=True)
        if r.returncode: raise tree.NoReference('g++ '+r.stderr[:300])
        s.l=ctypes.CDLL(folder+'/tb.so'); s.l.mk.restype=ctypes.c_void_p; s.l.go.argtypes=[ctypes.c_void_p,ctypes.c_void_p]
        s.b=(ctypes.c_uint32*s.size)(); s.m=s.l.mk()
    def new(s): s.m=s.l.mk()
    def go(s,inp):
        for d,n,w in s.P:
            if d=='IN':
                o,k,_=s.io[n]; x=inp.get(pretty(n),0)
                for j in range(k): s.b[o+j]=x>>32*j&0xffffffff
        s.l.go(s.m,s.b); r={}
        for d,n,w in s.P:
            if d=='OUT': o,k,_=s.io[n]; r[pretty(n)]=sum(s.b[o+j]<<32*j for j in range(k))&(1<<w)-1
        return r
CLIENT=['--x-assign','0','--x-initial','0']
def stim(r,w,old):
    k=r.random()
    if k<.2: return old
    if k<.7: return r.getrandbits(w)
    if k<.8: return r.getrandbits(w)&r.getrandbits(w)&r.getrandbits(w)
    return (r.choice((0,0,1<<w,1<<w-1))+r.randrange(-3,4))&(1<<w)-1
def judge(f,top,clock=None,ticks=300,seed=1,opts=CLIENT,seeds=2,resets=None):
    fold=tempfile.mkdtemp(prefix='my_')
    try:
        try:
            tree.verilator([f],top,fold); t=tree.load(fold)
            if clock is None:
                ck,rs=netlist.clocks_of(t); tried=check.periods(ck)
            else: tried,rs=[check.clocks(clock)],set(resets or ())
        except tree.Stop as e: return 'stop',str(e)
        m=Theirs([f],top,fold,opts) if not os.path.exists(fold+'/x') else None
        w={pretty(n):x for d,n,x in m.P if d=='IN'}; res=[]; arr={n for n in ()}
        for clk in tried:
            try: fn,net=netlist.translate(t,dict(clk),lambda:tree.divisions([f],top))
            except tree.Stop as e: res.append(('stop',str(e))); continue
            seq=bool(fn.regs or fn.mems)
            for sd in range(seed,seed+seeds):
                r=random.Random(sd); m.new(); inp={n:0 for n in w}; ports={n for n in w}
                th=m.go(inp)
                if seq:
                    g,info=abbassa.abbassa(fn); o=Ours(g.testo()); att,h=info['attivi'],info['periodo_comune']
                extra={n for _,n,_ in fn.ingressi}-set(w)
                if extra: return 'skip',f'array ports {sorted(extra)[:3]}'
                for k in range(ticks):
                    T=(k//len(att))*h+att[k%len(att)][0] if seq else 0
                    last=((k-1)//len(att))*h+att[(k-1)%len(att)][0] if seq and k else -1
                    if seq:
                        for u in range(last+1,T):
                            for n,(p,ph) in clk.items(): inp[n]=int(u>=ph and (u-ph)%p<p//2)
                            m.go(inp)
                    for n in w:
                        if n in clk and seq: continue
                        if n in rs or re.search('rst|reset',n): inp[n]=(inp[n]^1 if r.random()<.12 else inp[n])
                        else: inp[n]=stim(r,w[n],inp[n])
                    th=m.go(inp); us=o.look(inp) if seq else comb_eval(fn,inp)
                    for n,x in us.items():
                        if n in th and th[n]!=x: return 'different',f'clk={clk} seed {sd} tick {k} output {n}: ours {x:#x}, Verilator {th[n]:#x}'
                    if seq:
                        for n,(p,ph) in clk.items(): inp[n]=int(T>=ph and (T-ph)%p<p//2)
                        m.go(inp); o.tick()
            res.append(('same',f'{len(fn.regs)} regs {len(fn.nodi)} ops'))
        res.sort(key=lambda x:['stop','same'].index(x[0])); return res[-1] if res[0][0]!='stop' else (('same' if res[-1][0]=='same' else 'stop'),res[0][1])
    except tree.NoReference as e: return 'no reference',str(e)[:200]
    finally: shutil.rmtree(fold,ignore_errors=True)
def apart(f,top,clock=None,limit=90,**k):
    import select,signal,json,traceback,resource
    r,w=os.pipe(); c=os.fork()
    if not c:
        try:
            os.setsid(); os.close(r); resource.setrlimit(resource.RLIMIT_AS,(3<<30,)*2)
            try: x=judge(f,top,clock,**k)
            except BaseException as e: x=('broken',repr(e)[:200]+' '+' < '.join(f'{q.name}:{q.lineno}' for q in reversed(traceback.extract_tb(e.__traceback__)[-3:])))
            os.write(w,json.dumps(x).encode()[:60000])
        finally: os._exit(0)
    os.close(w); buf=b''
    import time; t0=time.time()
    while True:
        if not select.select([r],[],[],max(0,t0+limit-time.time()))[0]:
            os.killpg(c,9); os.waitpid(c,0); os.close(r); return 'slow',''
        b=os.read(r,65536)
        if not b: break
        buf+=b
    os.close(r); os.waitpid(c,0); return tuple(json.loads(buf)) if buf else ('broken','died')
if __name__=='__main__':
    from concurrent.futures import ThreadPoolExecutor
    fs=sorted(sum((glob.glob(a) for a in sys.argv[1:]),[])); runtime()
    def one(f): t=open(f).read(); return f,apart(f,re.findall(r'^\s*module\s+(\w+)',t,re.M)[-1])
    with ThreadPoolExecutor(int(os.environ.get('J','2'))) as p:
        for f,x in p.map(one,fs): print(os.path.basename(f),'|',x[0],'|',x[1][:300],flush=True)
