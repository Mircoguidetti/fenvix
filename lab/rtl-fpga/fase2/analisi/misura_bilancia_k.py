# MISURA (script del revisore del giro 3 del piano, copiato com'è): costruisce l'FNX-W bilanciato, misura il cammino e lo
# compila ed esegue con mgen. Uso: venv/python analisi/misura_bilancia_k.py file.fnx --k K --cicli N
import sys,collections,heapq
Q='/home/claude/fenvix/lab/rtl-fpga/fase2/compilatore'; sys.path[:0]=[Q,Q+'/../motore',Q+'/../../fase1/fnxir']
import fnx,legalizza,mgen
orig=legalizza.legalizza
def bilancia(W):
    I=W.istr
    prod={d['rd']:k for k,d in enumerate(I) if d['rd'] is not None}
    usi=collections.Counter()
    for d in I:
        for c in ('a','b','c','d'):
            if c in d: usi[d[c]]+=1
    for _n,_w,xs in W.uscite: usi.update(xs)
    for s in W.stato.values(): usi.update(s['next'])
    def figlio_fuso(x,op):  # x è prodotto da op stessa, usato solo dal padre
        j=prod.get(x)
        return j is not None and I[j]['nome']==op and usi[x]==1 and I[j]['a']!=I[j]['b']
    padri=collections.defaultdict(list)
    for k,d in enumerate(I):
        if d['nome'] in ('AND','OR','XOR') and d['a']!=d['b']:
            for c in ('a','b'):
                if figlio_fuso(d[c],d['nome']): padri[prod[d[c]]].append(k)
    nuovo=max(d['rd'] for d in I if d['rd'] is not None)+1
    out=[]; dep={}
    def depth(x):
        return dep.get(x,0)
    for k,d in enumerate(I):
        if k in padri: continue   # fuso nel padre
        if d['nome'] in ('AND','OR','XOR') and d['a']!=d['b']:
            fo=[]; st=[d['a'],d['b']]
            while st:
                x=st.pop()
                j=prod.get(x)
                if j is not None and j in padri: st+=[I[j]['a'],I[j]['b']]
                else: fo.append(x)
            h=[(depth(x),i,x) for i,x in enumerate(fo)]; heapq.heapify(h); cnt=len(fo)
            while len(h)>2:
                a=heapq.heappop(h); b=heapq.heappop(h)
                out.append({'nome':d['nome'],'rd':nuovo,'a':a[2],'b':b[2]}); dep[nuovo]=max(a[0],b[0])+1
                heapq.heappush(h,(dep[nuovo],cnt,nuovo)); nuovo+=1; cnt+=1
            a=heapq.heappop(h); b=heapq.heappop(h)
            out.append({'nome':d['nome'],'rd':d['rd'],'a':a[2],'b':b[2]}); dep[d['rd']]=max(a[0],b[0])+1
        else:
            out.append(d)
            if d['nome']!='SET' and d['rd'] is not None:
                dep[d['rd']]=1+max([depth(d[c]) for c in ('a','b','c','d') if c in d],default=0)
    W.istr=out
    return W
def nuova(f):
    W=orig(f); n0=len(W.istr); W=bilancia(W); print('istruzioni',n0,'->',len(W.istr),'cammino',mgen.cammino(W),file=sys.stderr); return W
if __name__=='__main__':
    if sys.argv[1]=='solo':
        for p in sys.argv[2:]:
            W=orig(fnx.leggi_testo(open(p).read())); a=mgen.cammino(W); n=len(W.istr); W=bilancia(W); print(p,'prima',a,n,'dopo',mgen.cammino(W),len(W.istr))
    else:
        legalizza.legalizza=nuova; sys.argv=[sys.argv[0]]+sys.argv[1:]+['--senza-lut','--senza-bilancia','--senza-catene']; mgen.main()  # C0 + C5a di questo script: senza la LUT (C5) e senza il bilanciamento di mgen
