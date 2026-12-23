# legge l'albero di Verilator (--json-only) di un file con un top: porte, clock (chiusura sulle istanze), reset, registri
import os,sys; QUI=os.path.dirname(os.path.abspath(__file__)); LAV=os.environ.get('RACC_LAVORO','/tmp/racc-lavoro'); sys.path.insert(0,QUI)
import lancia
import json,subprocess,glob,re,os
def leggi(file_v,top,cart):
    r=lancia.run(['verilator','--json-only','--Mdir',cart,'-Wno-lint','-Wno-fatal','-Wno-style','--no-timing','--quiet','--top-module',top,*file_v],capture_output=True,text=True,timeout=30)
    j=glob.glob(cart+'/*.tree.json')
    if r.returncode or not j: return None
    t=json.load(open(j[0])); ad={}
    def walk(n,f):
        st=[n]
        while st:
            x=st.pop()
            if isinstance(x,dict): f(x); st.extend(v for v in x.values() if isinstance(v,(dict,list)))
            elif isinstance(x,list): st.extend(x)
    walk(t,lambda x: ad.__setitem__(x.get('addr'),x) if x.get('addr') else None)
    mods=[m for m in t['modulesp'] if m.get('type')=='MODULE']
    fronti={}  # addr modulo -> insieme addr porte su un fronte
    def ref(n):
        out=[]; walk(n,lambda x: out.append(x.get('varp')) if x.get('type')=='VARREF' else None); return out
    dati={}
    for m in mods:
        porte=[v for v in m.get('stmtsp',[]) if v.get('type')=='VAR' and v.get('direction') in('INPUT','OUTPUT','INOUT')]
        fr=set(); ali={}; celle=[]; cnt=[0,0]
        def f(x):
            ty=x.get('type')
            if ty=='SENITEM' and x.get('edgeType') in('POS','NEG','BOTH'): fr.update(ref(x)); cnt[0]+=1
            elif ty=='ASSIGNW':
                l=ref(x.get('lhsp')); rr=ref(x.get('rhsp'))
                if len(l)==1 and len(rr)==1: ali[l[0]]=rr[0]
            elif ty=='CELL': celle.append(x)
        walk(m,f); dati[m['addr']]=(porte,fr,ali,celle,cnt[0],m)
    memo={}
    def clk(a):
        if a in memo: return memo[a]
        memo[a]=(set(),0)
        if a not in dati: return memo[a]
        porte,fr,ali,celle,n,m=dati[a]; s=set(fr)
        for c in celle:
            sc,sn=clk(c.get('modp')); n+=sn
            for p in c.get('pinsp',[]):
                if p.get('modVarp') in sc: s.update(ref(p.get('exprp')))
        for _ in range(20):
            nuovi={ali[x] for x in s if x in ali}-s
            if not nuovi: break
            s|=nuovi
        ind={p['addr'] for p in porte if p['direction']=='INPUT'}
        memo[a]=(s&ind,n); return memo[a]
    m=[x for x in mods if x.get('origName')==top or x.get('name')==top]
    if not m: return None
    m=m[0]; porte=dati[m['addr']][0]; s,n=clk(m['addr'])
    def larg(v):
        d=ad.get(v.get('dtypep'))
        for _ in range(5):
            if d and d.get('type')=='REFDTYPE': d=ad.get(d.get('refDTypep'))
        if not d or d.get('type')!='BASICDTYPE': return None
        g=d.get('range')
        if not g: return {'integer':32,'int':32,'byte':8,'shortint':16,'longint':64,'real':None,'string':None,'time':64}.get(d.get('keyword'),1)
        a,b=g.split(':'); return abs(int(a)-int(b))+1
    P=[(v['name'],v['direction'],larg(v),v['addr'] in s) for v in porte]
    return P,n
