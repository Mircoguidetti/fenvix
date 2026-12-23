import sys, os, random, json, hashlib, struct, ctypes as C, tempfile, traceback, collections
sys.path[:0]=['/tmp/giroC1-est/rtl/runtime-host/prove','/tmp/giroC1-est/rtl/fase1/fnxir']
import lib
from lib import L,u32
from ops import OPS
W_CH=[1,3,15,16,17,31,32,33,47,48,49,63,64,65,96,97,128,200]
p16=lambda w:(w+15)//16
p32=lambda w:(w+31)//32
BIN=['and','or','xor','add','sub','mul','divu','divs','modu','mods']
CMP=['eq','ne','ult','ule','ugt','uge'];SCMP=['slt','sle','sgt','sge']
class Prog:
    def __init__(s,r):
        s.F=r.randint(1,8); s.NC=r.randint(1,5)
        cores=[(f,c) for f in range(s.F) for c in range(s.NC)]
        r.shuffle(cores); cores=cores[:r.randint(1,len(cores))]
        s.cores=cores; free={c:r.randint(0,6) for c in cores}; s.dbl=set()
        def posto(d):
            c=r.choice(cores)
            if d:
                free[c]+=free[c]&1; q=free[c]; free[c]+=2; s.dbl.add((*c,q))
            else: q=free[c]; free[c]+=r.choice([1,1,1,3])
            return [*c,q]
        s.reg={};s.fuori={}
        n=r.randint(1,8)
        s.mem={}
        base=collections.defaultdict(lambda:r.randint(0,5))
        for i in range(r.randint(0,4)):
            c=r.choice(cores); w=r.choice(W_CH); d=r.choice([1,2,3,7,8,33])
            s.mem[f'M{i}']=dict(fpga=c[0],core=c[1],base=base[c],w=w,parole_per_voce=p16(w),profondita=d); base[c]+=p16(w)*d+r.choice([0,0,2])
        names=[(f'r{i}',r.choice(W_CH)) for i in range(n)]
        s.der=[];dn=[]
        if s.mem:
            for i in range(r.randint(0,6)):
                m=r.choice(list(s.mem)); dn.append((f'd{i}',s.mem[m]['w'],m))
        allr=names+[(a,b) for a,b,_ in dn]
        r.shuffle(allr)
        for nm,w in allr:
            d=r.random()<.5
            pad=[posto(d if r.random()<.8 else not d) for _ in range(p16(w))]
            cop=[[p if r.random()<.3 else posto(r.random()<.5) for p in pad] for _ in range(r.choice([0,0,1,3]))]
            s.reg[nm]=dict(w=w,padrone=pad,copie=cop)
        fo=0
        for idx,nm in enumerate(s.reg):
            for q in range(p16(s.reg[nm]['w'])):
                k=r.choice([0,0,0,1,2,40]) if r.random()<.3 else 0
                s.fuori[idx,q]=[(r.randrange(s.F),fo+z) for z in range(k)]; fo+=k
        s.parts={}
        for nm,w in names+[(a,b) for a,b,_ in dn]:
            if r.random()<.5:
                b=0
                while b<w:
                    b+=r.choice([0,0,1,5,31])
                    if b>=w: break
                    ww=r.randint(1,min(w-b,r.choice([1,8,40,200])))
                    s.parts[f'p{len(s.parts)}']=dict(registro=nm,bit=b,w=ww); b+=ww
        s.inp={f'i{i}':r.choice(W_CH) for i in range(r.choice([0,1,2,5]))}
        s.out={}
        nout=r.randint(0,5); 
        for i in range(nout):
            if s.out and r.random()<.3:
                o=r.choice(list(s.out)); s.out[f'o{i}']=dict(s.out[o])
            else:
                w=r.choice(W_CH); s.out[f'o{i}']=dict(w=w,parole=[posto(r.random()<.5) for _ in range(p16(w))])
        s.arr=[r.random()<.7 for _ in s.out]
        s.cnd=[f'c{i}' for i in range(r.choice([0,1,2,16]))]
        # coni
        done=set()
        dset={a for a,_,_ in dn}
        for nm,w,m in dn:
            ok=[(x,y['w']) for x,y in s.reg.items() if x not in dset or x in done]
            ok+=[(x,y['w']) for x,y in s.parts.items() if y['registro'] not in dset or y['registro'] in done]
            nodi=[];nw=[]
            def arg(w=None,k=True):
                """(arg,w or None)"""
                if k and r.random()<.25:
                    ww=w or r.choice([1,4,33,70])
                    return ['k',r.choice([0,1,(1<<ww)-1,1<<ww-1,r.getrandbits(ww)])],None
                c=[(['r',a],b) for a,b in ok if w is None or b==w]+[(['n',i],b) for i,b in enumerate(nw) if w is None or b==w]*2
                if c: return r.choice(c)
                if w is None: w=r.choice([1,8,33])
                if r.random()<.6 and (ok or nw):
                    a,b=arg(None,False)
                    if b>=w: nodi.append(['extract',w,[a],[r.randint(0,b-w)]])
                    else:
                        nodi.append(['const',w-b,[],[r.getrandbits(w-b)]]);nw.append(w-b)
                        nodi.append(['concat',w,[a,['n',len(nodi)-1]] if r.random()<.5 else [['n',len(nodi)-1],a],[]])
                else: nodi.append(['const',w,[],[r.getrandbits(w)]])
                nw.append(w); return ['n',len(nodi)-1],w
            for _ in range(r.randint(0,10)):
                op=r.choice(BIN+CMP+SCMP+['shl','shru','shrs','mux','extract','concat','repl','const'])
                w0=r.choice([1,2,5,16,31,32,33,64,65,100])
                if op in BIN: a=[arg(w0)[0],arg(w0)[0]];x=[op,w0,a,[]]
                elif op in CMP: x=[op,1,[arg(w0)[0],arg(w0)[0]],[]]
                elif op in SCMP: x=[op,1,[arg(w0,False)[0],arg(w0)[0]],[]]; 
                elif op[:2]=='sh': x=[op,w0,[arg(w0)[0],arg()[0]],[]]
                elif op=='mux': x=[op,w0,[arg(1)[0],arg(w0)[0],arg(w0)[0]],[]]
                elif op=='extract':
                    a,b=arg(None,False); ww=r.randint(1,b); x=[op,ww,[a],[r.randint(0,b-ww)]]
                elif op=='concat':
                    z=[arg(None,False) for _ in range(r.randint(1,6))]; x=[op,sum(b for _,b in z),[a for a,_ in z],[]]
                elif op=='repl': a,b=arg(None,False); x=[op,b*r.randint(1,5),[a],[]]
                else: x=[op,w0,[],[r.getrandbits(w0)]]
                nodi.append(x);nw.append(x[1])
            D=s.mem[m]['profondita']
            q=r.random()
            if q<.5:  # indirizzo spesso buono
                a,b=arg(None,False); bb=max(1,min(b,D.bit_length())); nodi.append(['extract',bb,[a],[0]]);ind=['n',len(nodi)-1]
            elif q<.6: ind=['k',r.choice([0,D-1,D,1<<32,(1<<64)+0])]
            else: ind=arg()[0]
            s.der.append(dict(registro=nm,memoria=m,nodi=nodi,indirizzo=ind)); done.add(nm)
        s.base_regs=[a for a,_ in names]
        s.doc=dict(isa=4,voli=1,F=s.F,NX=s.NC,NY=1,R=2048,W=4096,core=[],registri=s.reg,uscite=s.out,memorie=s.mem,ingressi={a:dict(w=b) for a,b in s.inp.items()},
          pacchi=s.parts,derivati=s.der,condizioni=s.cnd,lotti=[])
        s.istr=[]
        for f,c in cores:
            k=r.randint(0,3); s.doc['core'].append(dict(fpga=f,core=c,inizio=len(s.istr),lunghezza=k)); s.istr+=[r.getrandbits(64) for _ in range(k)]
        s.salt=r.getrandbits(64)
    def scrivi(s,n):
        b=struct.pack(f'<{len(s.istr)}Q',*s.istr); open(n+'.fnxp.bin','wb').write(b)
        json.dump(dict(s.doc,bin_sha256=hashlib.sha256(b).hexdigest()),open(n+'.fnxp.json','w'))
    # stato: (regs dict (tutti), mems dict, outs)
    def val(s,st,nm):
        if nm in s.parts: p=s.parts[nm]; return st[0][p['registro']]>>p['bit']&(1<<p['w'])-1
        return st[0][nm]
    def rider(s,st):
        for d in s.der:
            V=[]
            def g(a,wd):
                if a[0]=='k': return a[1],wd
                if a[0]=='n': return V[a[1]]
                return s.val(st,a[1]),(s.parts.get(a[1]) or s.reg.get(a[1]))['w']
            for op,w,args,i in d['nodi']:
                z=[g(a,None) for a in args]
                other=next((b for _,b in z if b),1) if op in CMP+SCMP else w
                z=[(a,b or other) for a,b in z]
                V.append((OPS[op][2](w,[b for _,b in z],[a for a,_ in z],i),w))
            a=g(d['indirizzo'],1)[0]; M=st[1][d['memoria']]
            st[0][d['registro']]=M[a] if a<len(M) else 0
    def zero(s):
        r=random.Random(s.salt); st=[{n:(r.getrandbits(s.reg[n]['w'])) if n in s.base_regs else 0 for n in s.reg},{n:[0]*m['profondita'] for n,m in s.mem.items()},None]
        s.rider(st); return st
    def passo(s,st,k,inp):
        h=hashlib.sha256(repr((s.salt,k,[st[0][n] for n in s.base_regs],sorted(st[1].items()),sorted(inp.items()),[st[0][d['registro']] for d in s.der])).encode()).digest()
        r=random.Random(h); 
        reg={n:r.choice([r.getrandbits(s.reg[n]['w']),st[0][n],(1<<s.reg[n]['w'])-1,0]) for n in s.base_regs}
        mem={n:list(m) for n,m in st[1].items()}
        for n,m in mem.items():
            for _ in range(2): m[r.randrange(len(m))]=r.getrandbits(s.mem[n]['w'])
        out={};seen={}
        for n,o in s.out.items():
            key=str(o['parole']); seen.setdefault(key,r.getrandbits(o['w'])); out[n]=seen[key]
        par=sum((r.random()<.1)<<i for i in range(len(s.cnd)))
        ns=[reg|{d['registro']:0 for d in s.der},mem,out]; s.rider(ns); return ns,par
def copia(st): return [dict(st[0]),{n:list(m) for n,m in st[1].items()},st[2] and dict(st[2])]

class Mac:
    def __init__(s,p,r):
        s.p=p;s.r=r;s.P={};s.err=[];s.car=False;s.j=0;s.fermi=None;s.dirty=False
        st=lib.Strada(x=None); s.uso_posto=bool(p.dbl)
        s.keep=[]
        for n in lib.FUNZIONI:
            if n=='avvisi' or (n=='posto' and not p.dbl) or (n=='fuori' and not any(p.fuori.values())) or (n=='arriva' and all(p.arr)): continue
            f=lib.FUNZIONI[n](s.w(n,getattr(s,'f_'+n))); s.keep.append(f); setattr(st,n,f)
        s.strada=st; s.idx=list(p.reg)
    def w(s,n,f):
        def g(_x,*a):
            try: return f(*a) or 0
            except BaseException: s.err.append(n+traceback.format_exc()); return 5 if n not in('posto','fuori','arriva') else 0
        return g
    def ph(s,p,k): 
        f,c,q=p; return (f,c<<20|(q+(k&1) if (f,c,q) in s.p.dbl else q))
    def fu(s,x,k): return (x[0],2<<18|(2*x[1]+(k&1)))
    def f_programma(s,d,i,n,e): assert i[:n]==s.p.istr
    def f_posto(s,f,c,r,k): return s.ph((f,c,r),k)[1]&0x3ffff
    def f_fuori(s,reg,q,k,out,mx):
        x=s.p.fuori[reg,q]
        for i in range(min(mx,len(x))): out[i].fpga,out[i].indirizzo=s.fu(x[i],k)
        return len(x)
    def f_arriva(s,u): return int(s.p.arr[u])
    def junk(s):
        for a in s.P: s.P[a]=s.r.getrandbits(17 if (a[1]>>18&3)==0 else 16)
    def tutti(s):
        A=set()
        for k in(0,1):
            for i,(n,x) in enumerate(s.p.reg.items()):
                for ps in [x['padrone'],*x['copie']]:
                    for q in ps: A.add(s.ph(q,k))
                for q in range(p16(x['w'])): A|={s.fu(z,k) for z in s.p.fuori[i,q]}
            for o in s.p.out.values(): A|={s.ph(q,k) for q in o['parole']}
        for m in s.p.mem.values():
            for z in range(m['parole_per_voce']*m['profondita']): A.add((m['fpga'],m['core']<<20|1<<18|m['base']+z))
        return A
    def metti(s,st,j,C=True):
        s.j=j
        s.P={a:s.r.getrandbits(17 if (a[1]>>18&3)==0 else 16) for a in s.tutti()}
        c=lambda:s.r.getrandbits(1)<<16 if C else 0
        if st[2]:
            for n,o in s.p.out.items():
                for q,p in enumerate(o['parole']): s.P[s.ph(p,j-1)]=st[2][n]>>16*q&0xffff|c()
        for i,(n,x) in enumerate(s.p.reg.items()):
            for ps in [x['padrone'],*x['copie']]:
                for q,p in enumerate(ps): s.P[s.ph(p,j)]=st[0][n]>>16*q&0xffff|c()
            for q in range(p16(x['w'])):
                for z in s.p.fuori[i,q]: s.P[s.fu(z,j)]=st[0][n]>>16*q&0xffff
        for n,m in s.p.mem.items():
            for v,e in enumerate(st[1][n]):
                for q in range(m['parole_per_voce']): s.P[m['fpga'],m['core']<<20|1<<18|m['base']+v*m['parole_per_voce']+q]=e>>16*q&0xffff
    def togli(s):
        R={}
        for i,(n,x) in enumerate(s.p.reg.items()):
            v=0
            for q in range(p16(x['w'])):
                a={s.P[s.ph(ps[q],s.j)]&0xffff for ps in [x['padrone'],*x['copie']]}|{s.P[s.fu(z,s.j)] for z in s.p.fuori[i,q]}
                assert len(a)==1,('copie diverse',n,q); v|=a.pop()<<16*q
            R[n]=v
        M={n:[sum(s.P[m['fpga'],m['core']<<20|1<<18|m['base']+v*m['parole_per_voce']+q]<<16*q for q in range(m['parole_per_voce'])) for v in range(m['profondita'])] for n,m in s.p.mem.items()}
        return [R,M,None]
    def f_carica(s,e): s.metti(s.p.zero(),0); s.car=True; s.fermi=None
    def f_leggi(s,f,a,d,n,e):
        assert s.car and 0<n<=32768
        for i in range(n): d[i]=s.P[f,a+i]
    def f_scrivi(s,f,a,d,n,e):
        assert s.car and 0<n<=32768
        for i in range(n):
            assert (f,a+i) in s.P and d[i]<65536; s.P[f,a+i]=d[i]
    def f_scrivi_ciclo(s,j,e): assert s.car; s.j=j; s.junk(); s.fermi=None
    def leggi_in(s,v):
        o={};p=0
        for n,w in s.p.inp.items(): o[n]=lib.da_parole(v,p32(w),p); assert o[n]>>w==0; p+=p32(w)
        return o
    def f_ingressi_fermi(s,v,e): s.fermi=s.leggi_in(v)
    def f_corsa(s,c,fatti,e):
        c=c.contents; assert s.car and c.j0==s.j and c.N>0
        st=s.togli(); 
        chk=copia(st); s.p.rider(chk); assert chk[0]==st[0],'derivati vecchi'
        G=[];chi=c.j0;U=[];k=c.j0;fine=c.j0+c.N
        nb=sum(map(p32,s.p.inp.values()))
        def dai():
            kk,o,p=U.pop(0); v=0;pos=0
            for (n,x),a in zip(s.p.out.items(),s.p.arr):
                if a: v|=o[n]<<32*pos; pos+=p32(x['w'])
            assert c.uscite(c.n,kk,lib.in_parole(v,pos) if pos else None,p)==0
        while True:
            if c.fermi: i=s.fermi if s.p.inp else {}; assert i is not None
            else:
                if c.reattivo:
                    while U: dai()
                lim=min(fine-1,k+(0 if c.reattivo else s.r.choice([0,0,1,5,40])))
                while chi<=lim:
                    b=(u32*(nb+1))(*[0xffffffff]*(nb+1)); assert c.gruppo(c.n,chi,b)==0; G.append(s.leggi_in(b)); chi+=1
                i=G.pop(0)
            st,par=s.p.passo(st,k,i); U.append((k,st[2],par)); k+=1
            if k==fine or par&c.maschera: break
            while U and s.r.random()<.5: dai()
        while U: dai()
        s.metti(st,k); fatti[0]=k-c.j0
        if not c.fermi: s.fermi=None
class Bench:
    def __init__(s,p,r):
        s.p=p;s.r=r;s.log=[];s.usc=[];s.err=[];s.pin=0;s.pout=set();s.reat=False
        s.F=(lib.F_GRUPPO(s.w(s.i)),lib.F_BUSCITE(s.w(s.u)))
    def w(s,f):
        def g(_x,*a):
            try: return f(*a) or 0
            except BaseException: s.err.append(traceback.format_exc()); return 1
        return g
    def i(s,k,v):
        if s.reat and s.haus and s.j0<k: assert s.usc and s.usc[-1][0]==k-1,('reattivo',k,s.usc[-1:])
        assert all(v[z]==0 for z in range(sum(map(p32,s.p.inp.values()))))
        x={n:s.r.choice([0,(1<<w)-1,s.r.getrandbits(w)]) for n,w in s.p.inp.items()}; bad=s.r.random()<s.pin
        pos=0;largo=None
        if bad and s.r.random()<.5:
            c=[n for n,w in s.p.inp.items() if w%32]
            if c: largo=s.r.choice(c)
        for n,w in s.p.inp.items(): lib.metti(v,pos,x[n]|((1<<w) if n==largo else 0),p32(w)); pos+=p32(w)
        s.log.append((k,None if bad else x)); return 1 if bad and not largo else 0
    def u(s,k,v):
        o={};pos=0
        for (n,x),a in zip(s.p.out.items(),s.p.arr):
            if a: o[n]=lib.da_parole(v,p32(x['w']),pos); pos+=p32(x['w'])
        s.usc.append((k,o)); return 7 if k in s.pout else 0
C_=collections.Counter()
def run(seed,steps):
    r=random.Random(seed); p=Prog(r)
    with tempfile.TemporaryDirectory(dir='/tmp/giroC1-est') as t:
        p.scrivi(t+'/x'); m=Mac(p,random.Random(seed+1)); rt=lib.Rt(t+'/x',m.strada)
        def ck():
            assert not m.err,m.err[0]; assert not b.err,b.err[0]
        b=Bench(p,random.Random(seed+2)); rt.carica(); st=p.zero(); j=0; Q=[]; qe=False; fer=None; fot=[]; bad=False; pez=0
        def ug():
            ck(); assert rt.ciclo()==j
            for n in p.reg: assert rt.leggi(0,n)==st[0][n],(n,)
            for n in p.parts: assert rt.leggi(0,n)==p.val(st,n),n
            for n,x in p.mem.items(): 
                assert rt.leggi(0,n,0,x['profondita'])==st[1][n]
                a=r.randint(0,x['profondita']); z=r.randint(0,x['profondita']-a); assert rt.leggi(0,n,a,z)==st[1][n][a:a+z]
            for n in p.out:
                if j: assert rt.leggi(2,n)==st[2][n]
            assert rt.in_coda()==len(Q)+qe; ck()
        ug()
        for step in range(steps):
            a='ripr' if bad and r.random()<.7 else 'car' if bad else r.choice(['corri']*6+['dep']*4+['foto','foto','ripr','car','scarta','pezzo'])
            if a=='ripr' and not fot: a='car' if bad else 'corri'
            C_[a]+=1
            if a=='car': rt.carica(); st=p.zero(); j=0;Q=[];qe=False;fer=None;bad=False
            elif a=='scarta': rt.scarta(); Q=[];qe=False
            elif a=='pezzo': pez=r.choice([1,2,3,7,65536,2**32-1]); rt.imposta(pez)
            elif a=='foto':
                f=rt.fotografa()
                if r.random()<.5: rt.salva(f,t+'/f'); L.fnxrt_foto_libera(f); f=rt.foto_da(t+'/f')
                if r.random()<.25:   # ciclo ai confini (cambia la parita' solo se torna uguale)
                    rt.salva(f,t+'/f'); d=bytearray(open(t+'/f','rb').read())
                    nj=r.choice([2**32-3,2**32-2,2**32-1,2**32,2**63-2,2**64-60]); nj+=0
                    if j:
                        d[40:48]=struct.pack('<Q',nj); d[-32:]=hashlib.sha256(d[:-32]).digest(); open(t+'/f','wb').write(d); L.fnxrt_foto_libera(f); f=rt.foto_da(t+'/f')
                        fot.append((f,copia(st),nj,list(Q),qe)); continue
                fot.append((f,copia(st),j,list(Q),qe))
            elif a=='ripr':
                f,s2,j,q2,qe=r.choice(fot); rt.ripristina(f); st=copia(s2); Q=list(q2); fer=None;bad=False
                if r.random()<.3:  # libreria nuova
                    rt.salva(f,t+'/g'); m2=Mac(p,random.Random(r.random())); r2=lib.Rt(t+'/x',m2.strada); r2.carica()
                    for z in fot: pass
                    f2=r2.foto_da(t+'/g'); r2.ripristina(f2); L.fnxrt_foto_libera(f2); rt.chiudi(); rt=r2; m=m2
                    if pez: rt.imposta(pez)
            elif a=='dep':
                cose=[];ds={d['registro'] for d in p.der}
                nm=[n for n in p.reg if n not in ds]+[n for n,x in p.parts.items() if x['registro'] not in ds]*2+list(p.mem)
                for _ in range(r.choice([1,1,2,5,20])):
                    n=r.choice(nm); rv=lambda w:r.choice([0,(1<<w)-1,1<<w-1,r.getrandbits(w)])
                    if n in p.mem:
                        x=p.mem[n]; v0=r.randint(0,x['profondita']); k=r.randint(0,x['profondita']-v0); vs=[rv(x['w']) for _ in range(k)]
                        st[1][n][v0:v0+k]=vs; cose.append((n,v0,vs))
                    elif n in p.parts:
                        x=p.parts[n]; v=rv(x['w']); R=x['registro']; st[0][R]=st[0][R]&~((1<<x['w'])-1<<x['bit'])|v<<x['bit']; cose.append((n,0,[v]))
                    else: v=rv(p.reg[n]['w']); st[0][n]=v; cose.append((n,0,[v]))
                p.rider(st); rt.deposita(cose)
            elif a=='corri':
                mode=r.randint(0,2); n=r.choice([0,1,1,2,3,8,20]); mask=r.choice([0,r.getrandbits(len(p.cnd)) if p.cnd else 0,(1<<len(p.cnd))-1])
                if j+n>=2**64: continue
                if mode==0 and n:
                    if Q or qe:
                        assert rt.corri(n,mask)[:2]==(4,0); rt.scarta(); Q=[];qe=False
                    if fer is None or r.random()<.3:
                        if p.inp and fer is None: assert rt.corri(n,mask)[:2]==(4,0)
                        nf=dict(fer or {})
                        for x,w in p.inp.items():
                            if fer is None or r.random()<.5: nf[x]=r.getrandbits(w); rt.ingresso(x,nf[x])
                        fer=nf
                b.pin=r.choice([0,0,.1]); b.pout={j+r.randint(0,20)} if r.random()<.3 else set(); b.log=[];b.usc=[];b.reat=mode==2;b.j0=j;b.haus=r.random()<.8
                bs=lib.Banco(x=None,reattivo=mode==2)
                if mode: bs.ingressi=b.F[0]
                if b.haus: bs.uscite=b.F[1]
                nob=mode==0 and not b.haus and r.random()<.5
                res=rt.corri(n,mask,None if nob else bs); ck()
                # modello
                if n and mode:
                    e0=j+len(Q); calls=list(b.log); 
                j0=j;left=n;exp=[0,0,0,-1];exus=[];li=0;used=0
                P=pez or (65536 if mode or b.haus and not nob else 2**32-1)
                log=list(b.log)
                full=[('g',x) for x in Q]+([('e',)] if qe else [])
                nx=j+len(Q)
                pos=0
                if not qe or True:
                    exp_k=nx
                    after_err=qe
                    for k,x in log:
                        # chiamate in ordine; dopo un errore riparte da k solo se l'errore e' stato dato (corsa finita: quindi mai qui)
                        assert not after_err and k==exp_k,('chiamate',k,exp_k); full.append(('g',x) if x is not None else ('e',)); exp_k+=1; after_err=x is None
                code=0
                while left and not code and not exp[2]:
                    N=min(left,P); left-=0; done=0
                    if mode and full[pos][0]=='e':
                        code=8; full=full[:pos]+full[pos+1:]; assert pos==len(full); qe_new=False; break
                    if mode: fer=None
                    while done<N:
                        if mode:
                            if full[pos][0]=='e': code=8;bad=True;break
                            inp=full[pos][1];pos+=1
                        else: inp=fer
                        st,par=p.passo(st,j,inp); exus.append((j,{x:st[2][x] for x,a_ in zip(p.out,p.arr) if a_})); j+=1;done+=1
                        exp[1]+=1;exp[3]=par if p.cnd else -1
                        if par&mask: exp[2]=1
                        if b.haus and not nob and j-1 in b.pout: code=8;bad=True;break
                        if exp[2]: break
                    left-=done
                exp[0]=code
                assert list(res)==exp,(res,exp,L.fnxrt_errore(rt.r))
                if b.haus and not nob: assert b.usc==exus,('uscite',b.usc,exus)
                rest=full[pos:] ; Q=[x[1] for x in rest if x[0]=='g']; qe=any(x[0]=='e' for x in rest)
                if bad: Q=[];qe=False
                C_['corsa',mode,code,bad,exp[2]]+=1
                C_['coda']+=bool(Q)
            if bad:
                assert rt.in_coda()==0
                for g in (rt.fotografa,rt.scarta,lambda:rt.deposita([])):
                    try: g(); assert 0
                    except lib.Errore as e: assert e.codice==4
            else: ug()
        for f in fot: L.fnxrt_foto_libera(f[0])
        C_['der']+=len(p.der); C_['fuori1']+=sum(1 for d in p.der if p.val(st,d['registro']))
        rt.chiudi()
if __name__=='__main__':
    a,b=int(sys.argv[1]),int(sys.argv[2]); v0=lib.vive.value
    for s in range(a,b):
        try: run(s,int(sys.argv[3]) if len(sys.argv)>3 else 40)
        except BaseException: print('SEME',s); traceback.print_exc(); sys.exit(1)
    assert lib.vive.value==v0,'memoria persa'
    print('OK',b-a,dict(C_))
