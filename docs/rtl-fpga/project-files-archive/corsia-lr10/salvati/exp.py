import sys,pickle,struct,array
sys.path.insert(0,'/home/claude/fenvix/lab/rtl-fpga/o8-memorie')
import lr10,lut
f,out=sys.argv[1:3];p=f.split('/')[-1][1]
W,esp=lr10.programma('/tmp/lr/sm/pezzi',p);W=lut.fondi(W)[0]
d=pickle.load(open(f,'rb'));I=W.istr
core={z[3]:z[1] for z in d['nodi'] if z[0]=='op'}
base=d['NX']*d['NY']
nv=max([z['rd'] for z in I if z['rd'] is not None]+[x for s in W.stato.values() for x in s['parole']]+[x for s in W.ingressi.values() for x in s['parole']])+1
kind=[0]*nv  # 1 cost 2 ingr 3 stato
for z in I:
    if z['nome']=='SET':kind[z['rd']]=1
for s in W.ingressi.values():
    for x in s['parole']:kind[x]=2
for s in W.stato.values():
    for x in s['parole']:kind[x]=3
us=set(x for _n,_w,xs in W.uscite for x in xs)
a=array.array('i')
a.extend([d['NX'],d['NY'],nv]);a.extend(kind);a.extend([int(v in us) for v in range(nv)])
ops=[(k,z) for k,z in enumerate(I) if z['nome']!='SET']
ms={m:i for i,m in enumerate(W.memorie)}
a.append(len(ms));a.append(len(ops))
for k,z in ops:
    rd=[z[q] for q in 'abcd' if q in z];rip=z['c'] if z['nome'] in('ADDC','SUBB') else z['a'] if z['nome']=='GETC' else -1
    a.extend([core[k],-1 if z['rd'] is None else z['rd'],{'LLD':1,'LST':2}.get(z['nome'],0),ms[z['mem']] if 'mem' in z else -1,rip,len(rd)]+rd+[-1]*(4-len(rd)))
st=[(x,n) for s in W.stato.values() for x,n in zip(s['parole'],s['next'])]
a.append(len(st))
for x,n in st:a.extend([x,n,int(x in (esp or {}))])
a.tofile(open(out,'wb'));print(len(ops),len(st),nv)
