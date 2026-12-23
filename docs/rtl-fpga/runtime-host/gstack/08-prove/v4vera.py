"""la libreria sopra il modello di riferimento VERO del contratto v4 (isa-v4/modello_v4.py, V = 1), non sulla macchina finta"""
import sys,os; sys.dont_write_bytecode=True
sys.path[:0]=['/tmp/giroC1-est/rtl/runtime-host/prove','/home/claude/fenvix/lab/rtl-fpga/isa-v4']
import random,tempfile,struct,json,hashlib,traceback,collections,copy,ctypes as C
import lib; from lib import L,u32
import genera_v4 as G, modello_v4 as MV
from modello_v4 import Macchina,Programma
T=collections.Counter()
def conv(d,tab):
    N=[];M=[]          # M: per nodo ISA (indice valore, indice riporto)
    def n(op,w,a,i=()): N.append([op,w,list(a),list(i)]); return ['n',len(N)-1]
    def k(v,w=16): return n('const',w,[],[v])
    z1=lambda:k(0,1)
    def arg(x): 
        if x[0]=='k': return k(x[1]),None
        if x[0]=='r': return ['r',x[1]],None
        return M[x[1]]
    for op,cost,args in d['nodi']:
        a=[arg(x) for x in args]; v=[x[0] for x in a]; c=[x[1] for x in a]+[None]*4
        cy=None; W17=lambda x:n('concat',17,[z1(),x])
        if op=='SET': r=k(cost['v'])
        elif op in('ADD','ADDC','SUB','SUBB'):
            s=n('add' if op[0]=='A' else 'sub',17,[W17(v[0]),W17(v[1])])
            if op in('ADDC','SUBB') and c[2]: s=n('add' if op[0]=='A' else 'sub',17,[s,n('concat',17,[k(0),c[2]])])
            r=n('extract',16,[s],[0]); cy=n('extract',1,[s],[16])
        elif op=='GETC': r=n('concat',16,[k(0,15),c[0] or z1()])
        elif op=='MUL': r=n('mul',16,v)
        elif op=='MULH': r=n('extract',16,[n('mul',32,[n('concat',32,[k(0),x]) for x in v])],[16])
        elif op in('AND','OR','XOR'): r=n(op.lower(),16,v)
        elif op in('SHL','SHR','SRA'): r=n({'SHL':'shl','SHR':'shru','SRA':'shrs'}[op],16,[v[0],['k',cost['k']]])
        elif op=='FSHR': r=n('extract',16,[n('shru',32,[n('concat',32,[v[1],v[0]]),['k',cost['k']]])],[0])
        elif op=='SLICE':
            w=min(cost['w'],16); r=n('and',16,[n('shru',16,[v[0],['k',cost['lo']]]),k((1<<w)-1)])
        elif op in('SEQ','SLTU','SLTS'): r=n('concat',16,[k(0,15),n({'SEQ':'eq','SLTU':'ult','SLTS':'slt'}[op],1,v)])
        elif op=='MUX': r=n('mux',16,[n('extract',1,[v[2]],[0]),v[0],v[1]])
        elif op=='LUT':
            t=tab[cost['f']]; v=(v+[k(0)]*4)[:4]; r=k(0)
            for m in range(16):
                if t>>m&1:
                    q=k(0xffff)
                    for b in range(4): q=n('and',16,[q,v[b] if m>>b&1 else n('xor',16,[v[b],k(0xffff)])])
                    r=n('or',16,[r,q])
        else: raise Exception(op)
        T['op',op]+=1
        if cy is None and op!='x': cy=None
        M.append((r,cy))
    ind=arg(d['indirizzo'])[0]
    return dict(registro=d['registro'],memoria=d['memoria'],nodi=N,indirizzo=ind)
class V4:
    def __init__(s,p,r):
        s.p,s.r,s.err,s.m,s.k=p,r,[],None,[]
        st=lib.Strada(x=None)
        for n in lib.FUNZIONI:
            if n in('avvisi','arriva'): continue
            f=lib.FUNZIONI[n](s.w(getattr(s,'f_'+n),n)); s.k.append(f); setattr(st,n,f)
        s.st=st; s.reg=list(p.registri)
    def w(s,f,n):
        def g(_x,*a):
            try: return f(*a) or 0
            except BaseException: s.err.append(traceback.format_exc()); return 5
        return g
    def f_programma(s,*a): pass
    def f_posto(s,f,c,r,k): return s.m._posto(f,c,r,k)
    def f_fuori(s,reg,q,k,o,mx):
        x=[(f,c<<20|2<<18|2*po+(k&1)) for i,f,c,po in s.p.cassette[s.reg[reg]] if i==q]
        for i in range(min(mx,len(x))): o[i].fpga,o[i].indirizzo=x[i]
        T['cassette']+=len(x); return len(x)
    def f_carica(s,e):
        s.m=Macchina(s.p,s.r.random(),(1,s.r.choice([1,5,60])),s.r.choice([0,.05]),s.r.choice(['lotto','coppia','mittente']),s.r.choice([0,30])); s.m.avvelena()
    def f_leggi(s,f,a,d,n,e):
        s.m.j
        for i in range(n):
            x=a+i; c,sp,q=x>>20,x>>18&3,x&0x3ffff; g=s.m.fpga[f]
            d[i]=g.V[c][q]|g.C[c][q]<<16 if sp==0 else g.M[c][q]
    def f_scrivi(s,f,a,d,n,e):
        s.m.j
        for i in range(n):
            x=a+i; c,sp,q=x>>20,x>>18&3,x&0x3ffff; g=s.m.fpga[f]
            if sp==0: g.V[c][q],g.C[c][q]=d[i]&0xffff,d[i]>>16
            elif sp==1: g.M[c][q]=d[i]
            else: g.K[c][q>>1][q&1]=d[i]
    def f_scrivi_ciclo(s,j,e):
        m=s.m; m.j
        for g in m.fpga: g.j=j
        m._numero_di_corsa(); m.pronti=m.senza_ingressi
        for g in m.fpga:                     # tutto a caso, tranne le costanti
            for c in g.nuclei:
                for q in range(s.p.W): g.M[c][q]=s.r.getrandbits(16)
                for q in range(s.p.R):
                    if (g.f,c,q) not in s.p.costanti: g.V[c][q],g.C[c][q]=s.r.getrandbits(16),s.r.getrandbits(1)
                for po in g.K[c]: po[:]=[s.r.getrandbits(16),s.r.getrandbits(16)]
    def ing(s,v): return {n:v[i] for i,n in enumerate(s.p.ingressi)}
    def f_ingressi_fermi(s,v,e): s.m.scrivi_ingressi_fermi(s.ing(v))
    def f_corsa(s,c,fatti,e):
        c=c.contents; m=s.m
        for n in s.reg: m.leggi_registro(n)     # il modello controlla copie e cassette
        def gr(k,_o=None):
            b=(u32*(len(s.p.ingressi)+1))(); assert c.gruppo(c.n,k,b)==0; return s.ing(b)
        o=m.corsa(c.N,None if c.fermi or c.reattivo else gr,c.maschera,gr if c.reattivo else None)
        for k in range(c.j0,m.j):
            v=[o[k][n,0] for n in s.p.uscite]
            assert c.uscite(c.n,k,(u32*(len(v)+1))(*v),m.parole[k])==0
        fatti[0]=m.j-c.j0
        sv=[(g_,c_,q_) for x in s.p.uscite.values() for (g_,c_,r_) in x['parole'] for q_ in [m._posto(g_,c_,r_,m.j-1)]]; sv=[(a,m.fpga[a[0]].V[a[1]][a[2]]) for a in sv]; m.avvelena()
        for a,v in sv: m.fpga[a[0]].V[a[1]][a[2]]=v
        if c.fermi: m.pronti=True               # avvelena rovina solo la copia di j+1: gli ingressi fermi si riscrivono
        if c.fermi and s.p.ingressi: m.scrivi_ingressi_fermi(s.ing(s.ult))
def una(seme):
    cir=G.Circuito(seme); r=random.Random(seme)
    fatto=G.anticipa(cir) if r.random()<.75 else cir
    try: doc,ist=G.compila(fatto,seme,1)
    except G.NonSta: T['non sta']+=1; return
    p=Programma(doc,ist); d=copy.deepcopy({k:v for k,v in doc.items() if k!='statistiche'}); d['derivati']=[conv(x,cir.tab) for x in doc['derivati']]
    parole=[]
    for c in d['core']:
        w=ist.get((c['fpga'],c['core']),[]); c['inizio'],c['lunghezza']=len(parole),len(w); parole+=w
    with tempfile.TemporaryDirectory(dir='/tmp/giroC1-est') as t:
        b=struct.pack(f'<{len(parole)}Q',*parole); open(t+'/x.fnxp.bin','wb').write(b); json.dump(dict(d,bin_sha256=hashlib.sha256(b).hexdigest()),open(t+'/x.fnxp.json','w'))
        s=V4(p,r); f0=s.f_ingressi_fermi
        def ff(v,e): s.ult=(u32*(len(p.ingressi)+1))(*[v[i] for i in range(len(p.ingressi))]); return f0(v,e)
        cb=lib.FUNZIONI['ingressi_fermi'](s.w(ff,'')); s.k.append(cb); s.st.ingressi_fermi=cb
        rt=lib.Rt(t+'/x',s.st); rt.carica(); it=G.Interprete(cir); j=0; out=None; foto=[]; Q={}; fer=None
        def ck():
            assert not s.err,s.err[0]
            assert rt.ciclo()==j
            for i in range(cir.nreg): assert rt.leggi(0,f'r{i}')==it.R[i],('r',i)
            for i in range(cir.nmem): assert rt.leggi(0,f'm{i}',0,cir.prof)==it.M[i]
            if out is not None:
                for i,v in enumerate(out): assert rt.leggi(2,f'u{i}')==v
        ck()
        for _ in range(12):
            a=r.random()
            if a<.55:
                mode=r.randint(0,2); n=r.choice([1,2,5,9]); mask=r.choice([0,1]); us=[]
                rt.imposta(1 if mode==2 else r.choice([1,3,65536]))
                if mode==0:
                    rt.scarta(); Q={}
                    if fer is None or r.random()<.5: 
                        fer=[r.getrandbits(16) for _ in range(cir.ninp)]
                        for i,v in enumerate(fer): rt.ingresso(f'i{i}',v)
                def ing(_x,k,v):
                    assert k not in Q; Q[k]=[r.getrandbits(16) for _ in range(cir.ninp)]
                    for i,x in enumerate(Q[k]): v[i]=x
                    return 0
                def usc(_x,k,v): us.append((k,[v[i] for i in range(len(cir.usc))])); return 0
                F=lib.F_GRUPPO(ing),lib.F_BUSCITE(usc); bb=lib.Banco(x=None,reattivo=mode==2,uscite=F[1])
                if mode: bb.ingressi=F[0]
                res=rt.corri(n,mask,bb); at=[];k0=j;fe=0
                assert not s.err,s.err[0]
                for k in range(j,j+n):
                    out,fe=it.ciclo(Q.pop(k) if mode else fer); at.append((k,out)); j+=1
                    if fe&mask: break
                if mode: fer=None
                assert res==(0,j-k0,fe&mask,fe) and us==at,(res,j-k0,fe,us,at); T['corse',mode]+=1; T['cicli']+=j-k0; T['fermate']+=fe&mask
                assert rt.in_coda()==len(Q)
            elif a<.75:
                cose=[]
                for _ in range(r.randint(1,4)):
                    if r.random()<.5: i,v=r.randrange(cir.nreg),r.getrandbits(16); it.R[i]=v; cose.append((f'r{i}',0,[v]))
                    elif cir.nmem: i,q,v=r.randrange(cir.nmem),r.randrange(cir.prof),r.getrandbits(16); it.M[i][q]=v; cose.append((f'm{i}',q,[v]))
                rt.deposita(cose); T['depositi']+=1; T['depositi con derivati']+=bool(d['derivati'])
            elif a<.88 or not foto:
                f=rt.fotografa(); rt.salva(f,t+'/f'); L.fnxrt_foto_libera(f); foto.append((rt.foto_da(t+'/f'),j,out,list(it.R),copy.deepcopy(it.M),dict(Q)))
            else:
                if r.random()<.5: rt.carica()
                f,j,out,R,M,q=r.choice(foto); rt.ripristina(f); it.R=list(R); it.M=copy.deepcopy(M); Q.clear(); Q.update(q); fer=None; T['ripristini']+=1
            ck()
        for f in foto: L.fnxrt_foto_libera(f[0])
        rt.chiudi(); T['programmi']+=1; T['con F>1']+=p.F>1; T['derivati']+=len(d['derivati'])
for q in range(int(sys.argv[1]),int(sys.argv[2])):
    try: una(q)
    except BaseException: print('SEME',q); traceback.print_exc(); sys.exit(1)
print(dict(T))
