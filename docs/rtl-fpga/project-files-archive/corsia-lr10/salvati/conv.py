import sys,pickle,array
sys.path.insert(0,'/home/claude/fenvix/lab/rtl-fpga/o8-memorie')
import lr10,lut
src,cal,out=sys.argv[1:4];p=src.split('/')[-1][1]
W,esp=lr10.programma('/tmp/lr/sm/pezzi',p);W=lut.fondi(W)[0]
d=pickle.load(open(src,'rb'));ks=[k for k,z in enumerate(W.istr) if z['nome']!='SET']
a=array.array('i');a.frombytes(open(cal,'rb').read());n,nv=a[0],a[1];base=d['NX']*d['NY']
nodi=[];po={};pt={}
for i in range(n):
    ti,c,de,k,x,t,s,j=a[2+8*i:10+8*i];nm=('op','invio','scrivi','copia','xinvio')[ti]
    nodi.append((nm,c,esp[x] if ti==4 else de if ti in(1,3) else None,ks[k] if ti==0 else None,x if ti else None,t))
    if s>=0:po[i]=s
    if j>=0:pt[i]=j
B={(base,v):b for v,b in enumerate(a[2+8*n:]) if b>=0}
pipe=lambda c:4 if c>=base else 14
def hop(u,v):return 4 if u>=base or v>=base else (v%d['NX']-u%d['NX'])%d['NX']+(v//d['NX']-u//d['NX'])%d['NY']
v=max(t+pipe(c)+(hop(c,de)+1 if ti in('invio','copia') else 0) for ti,c,de,k,x,t in nodi)
pickle.dump(dict(d,nodi=nodi,posto=po,porta=pt,banco=B,vcpl=v),open(out,'wb'));print('vcpl',v)
