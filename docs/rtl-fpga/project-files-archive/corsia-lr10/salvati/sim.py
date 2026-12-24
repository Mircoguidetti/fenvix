import sys,collections,heapq,pickle,random
sys.path.insert(0,'/home/claude/fenvix/lab/rtl-fpga/o8-memorie')
import lr10,lut
f=sys.argv[1];p=f.split('/')[-1][1]
W,esp=lr10.programma('/tmp/lr/sm/pezzi',p);W=lut.fondi(W)[0]
d=pickle.load(open(f,'rb'));I=W.istr;N=d['nodi'];base=d['NX']*d['NY'];L,Lf,S=d['L'],d['Lf'],d['salto'];NX,NY=d['NX'],d['NY']
r=random.Random(int(sys.argv[2]) if len(sys.argv)>2 else 7);M=65535
ini={};wid={}
def words(s):
    for j,x in enumerate(s['parole']):
        b=min(16,s['w']-16*j);ini[x]=r.getrandbits(b) if r.random()<.8 else r.choice([0,(1<<b)-1])
for s in W.stato.values():words(s)
for s in W.ingressi.values():words(s)
nxt={x:n for s in W.stato.values() for x,n in zip(s['parole'],s['next'])}
usc={x for _n,_w,xs in W.uscite for x in xs}
kost={z['rd']:z['v'] for z in I if z['nome']=='SET'}
T=W.tabella
def alu(z,g,c):
    n=z['nome']
    if n in('ADD','ADDC'):
        s=g('a')+g('b')+(c('c') if n=='ADDC' else 0);return s&M,s>>16
    if n in('SUB','SUBB'):
        s=g('a')-g('b')-(c('c') if n=='SUBB' else 0);return s&M,int(s<0)
    if n=='GETC':return c('a'),0
    if n=='MUL':return g('a')*g('b')&M,0
    if n=='MULH':return g('a')*g('b')>>16,0
    if n=='AND':return g('a')&g('b'),0
    if n=='OR':return g('a')|g('b'),0
    if n=='XOR':return g('a')^g('b'),0
    if n=='SHL':return g('a')<<z['k']&M,0
    if n=='SHR':return g('a')>>z['k'],0
    if n=='SRA':
        a=g('a');a-=(a>>15)<<16;return a>>z['k']&M,0
    if n=='FSHR':return ((g('b')<<16|g('a'))>>z['k'])&M,0
    if n=='SLICE':return g('a')>>z['lo']&((1<<z['w'])-1),0
    if n=='SEQ':return int(g('a')==g('b')),0
    if n=='SLTU':return int(g('a')<g('b')),0
    if n=='SLTS':return int((g('a')^32768)<(g('b')^32768)),0
    if n=='MUX':return (g('a') if g('c')&1 else g('b')),0
    if n=='LUT':
        a,b,c_,e=g('a'),g('b'),g('c'),g('d');t=T[z['f']];o=0
        for i in range(16):
            if t>>(((a>>i)&1)|((b>>i)&1)<<1|((c_>>i)&1)<<2|((e>>i)&1)<<3)&1:o|=1<<i
        return o,0
    raise Exception(n)
def mem0(m,a):return hash((m,a,12345))&M
# riferimento
ref={x:(v,0) for x,v in ini.items()};ref.update({x:(v,0) for x,v in kost.items()});mr={}
for z in I:
    n=z['nome']
    if n=='SET':continue
    if n=='LLD':
        a=(z['mem'],ref[z['a']][0]+z['i']);ref[z['rd']]=(mr.get(a,mem0(*a)),0)
    elif n=='LST':
        if ref[z['c']][0]&1:mr[(z['mem'],ref[z['a']][0]+z['i'])]=ref[z['b']][0]
    else:ref[z['rd']]=alu(z,lambda q:ref[z[q]][0],lambda q:ref[z[q]][1])
# registri
pipe=lambda c:Lf if c>=base else L
def hop(a,b):return S if a>=base or b>=base else (b%NX-a%NX)%NX+(b//NX-a//NX)%NY
def letti(t):
    ti,c,de,k,x,ts=t
    if ti=='op':return [I[k][q] for q in 'abcd' if q in I[k]]
    if ti=='invio':return [x]
    return [nxt[x]]
ult=collections.defaultdict(lambda:-1)
for z in N:
    for v in letti(z):ult[(z[1],v)]=max(ult[(z[1],v)],z[5])
B=d['banco'];fis=collections.defaultdict(set);vite=collections.defaultdict(list)
def un(c,v,part):return (c,B[(c,v)]) if c>=base else (c,part)
for z in N:
    ti,c,de,k,x,t=z
    if ti=='op' and I[k]['rd'] is not None:
        v=I[k]['rd'];vite[un(c,v,'p')].append((t,1<<60 if v in usc else max(t,ult[(c,v)]),v))
    elif ti=='invio':vite[un(de,x,'r')].append((t,max(t,ult[(de,x)]),x))
    elif ti=='scrivi':fis[un(c,x,'p')].add(x)
    elif ti=='copia':fis[un(de,x,'r')].add(x)
padr={z[4]:z[1] for z in N if z[0]=='scrivi'}
for (c,v) in ult:
    if v in kost or (v in ini and v not in nxt):fis[un(c,v,'p')].add(v)
reg={};R={};tetti=collections.Counter();mx=collections.Counter()
for u in set(vite)|set(fis):
    m={}
    for x in sorted(fis[u]):
        reg[(u[0],x)]=(u,len(m));R[(u,len(m))]=(ini[x] if x in ini else kost[x],0);m[x]=1
    pr=len(m);lib=[];occ=[]
    for a,b,x in sorted(vite[u]):
        while occ and occ[0][0]<=a:heapq.heappush(lib,heapq.heappop(occ)[1])
        if lib:q=heapq.heappop(lib)
        else:q=pr;pr+=1
        reg[(u[0],x)]=(u,q);heapq.heappush(occ,(b,q))
    lim=256 if u[0]>=base or u[1]=='r' else 1792
    kk='corsia' if u[0]>=base else u[1]
    mx[kk]=max(mx[kk],pr);tetti[kk]+=pr>lim
print('registri max',dict(mx),'unita oltre il tetto',dict(tetti))
err=collections.Counter();es={}
def E(n,z):
    err[n]+=1;es.setdefault(n,(z,I[z[3]] if z[3] is not None else None))
ev=[];volo={};ms={};xs={};seq=0;mv=collections.Counter()
lw={}
for z in sorted(N,key=lambda z:z[5]):
    ti,c,de,k,x,t=z
    while ev and ev[0][0]<=t:
        _,_,ri,val=heapq.heappop(ev)
        if ri[0]=='M':
            if val is not None:ms[ri[1]]=val
        else:R[ri]=val;volo.pop(ri,None)
    vals={}
    def rd(v):
        ri=reg.get((c,v))
        if ri is None:E('valore senza registro',z);return (0,0)
        if ri in volo and volo[ri]<t:E('lettura in volo',z)
        return R.get(ri,(0,0))
    if ti=='op':
        o=I[k];rv={q:rd(o[q]) for q in 'abcd' if q in o};n=o['nome']
        for q in rv:
            car=(n in('ADDC','SUBB') and q=='c') or n=='GETC'
            if car:
                if rv[q][1]!=ref[o[q]][1]:E('riporto letto sbagliato',z)
                # posto: arrivo con C=0
            if not(car) and rv[q][0]!=ref[o[q]][0]:E('operando sbagliato',z)
        if n=='LLD':
            a=(o['mem'],rv['a'][0]+o['i']);
            if d['mem_core'][o['mem']]!=c:E('mem altrove',z)
            if a in lw and lw[a]>t-L and lw[a]<t:E('LLD con LST in volo',z)
            val=(ms.get(a,mem0(*a)),0)
        elif n=='LST':
            a=(o['mem'],rv['a'][0]+o['i']);seq+=1
            if rv['c'][0]&1:lw[a]=t;heapq.heappush(ev,(t+L,seq,('M',a),rv['b'][0]))
            continue
        else:val=alu(o,lambda q:rv[q][0],lambda q:rv[q][1])
        ri=reg[(c,o['rd'])];arr=t+pipe(c)
    elif ti=='scrivi':
        val=(rd(nxt[x])[0],0);ri=reg[(c,x)];arr=t+pipe(c)
    elif ti=='xinvio':
        val=rd(nxt[x])[0]
        if val!=ref[nxt[x]][0] or esp[x]!=de:E('xsend',z)
        continue
    else:
        v=x if ti=='invio' else nxt[x];val=(rd(v)[0],0);ri=reg[(de,x)];arr=t+pipe(c)+hop(c,de)+1
    if ri in volo:E('due effetti in volo',z)
    volo[ri]=t;seq+=1;heapq.heappush(ev,(arr,seq,ri,val))
    if arr>d['vcpl']:E('oltre vcpl',z)
while ev:
    _,_,ri,val=heapq.heappop(ev)
    if ri[0]=='M':ms[ri[1]]=val
    else:R[ri]=val
bad=0
for z in N:
    if z[0] in('scrivi','copia'):
        c=z[1] if z[0]=='scrivi' else z[2]
        if R[reg[(c,z[4])]][0]!=ref[nxt[z[4]]][0]:err['stato finale']+=1
core_di={I[z[3]]['rd']:z[1] for z in N if z[0]=='op'}
for x in usc:
    if x in core_di and R[reg[(core_di[x],x)]][0]!=ref[x][0]:err['uscita']+=1
if ms!=mr:err['memoria']+=1
print('memorie scritte',len(mr),'stati',len(padr),'uscite',len(usc))
par=collections.Counter()
for m,q in W.memorie.items():par[d['mem_core'][m]]+=q['P']*q['n']
print('parole mem max',max(par.values()),'core mem',len(par))
xc=collections.Counter(z[1] for z in N if z[0]=='xinvio');print('xsend corsia',xc.get(base,0),'max core',max(xc.values()))
prog={}
for c in {z[1] for z in N if z[1]<base}:pass
pc=collections.defaultdict(list)
for z in N:pc[z[1]].append(z[5])
def par_(v):
    v=sorted(v);n=len(v);p=-1
    for a in v:n+=a>p+1;p=a
    return n
print('parole programma max normali',max(par_(v) for c,v in pc.items() if c<base))
print('ERRORI',dict(err));[print(n,v) for n,v in es.items()]
