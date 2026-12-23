# conta con il solo Verilator (nessuna conversione) quanti moduli arrivano al confronto
import os,sys; QUI=os.path.dirname(os.path.abspath(__file__)); LAV=os.environ.get('RACC_LAVORO','/tmp/racc-lavoro'); sys.path.insert(0,QUI)
import lancia
import json,sys,os,subprocess,tempfile,random,collections,glob,shutil,time
from concurrent.futures import ThreadPoolExecutor
def cammina(n,f):
    st=[n]
    while st:
        x=st.pop()
        if isinstance(x,dict):
            f(x); st.extend(x.values())
        elif isinstance(x,list): st.extend(x)
def uno(p):
    d=tempfile.mkdtemp(dir=LAV+'/t')
    try:
        try:
            r=lancia.run(['verilator','--json-only','--Mdir',d,'-Wno-lint','-Wno-fatal','-Wno-MULTITOP','--no-timing','--quiet','--bbox-unsup' if 0 else '-Wno-style','-I'+os.path.dirname(p),p],capture_output=True,text=True,timeout=20,cwd=d)
        except subprocess.TimeoutExpired: return p,'tempo',[]
        j=[x for x in glob.glob(d+'/*.tree.json')]
        if r.returncode or not j: return p,'rifiutato',[]
        if os.path.getsize(j[0])>20e6: return p,'grande',[]
        t=json.load(open(j[0])); ris=[]
        for m in t['modulesp']:
            if m.get('type')!='MODULE': continue
            i=o=io=0; c=collections.Counter()
            def f(x):
                ty=x.get('type')
                if ty=='SENITEM' and x.get('edgeType') in('POS','NEG','BOTH'): c['fronte']+=1
                elif ty in('DELAY','FORK','EVENTCONTROL','WAIT'): c['tempo']+=1
                elif ty=='CELL': c['ist']+=1
                elif ty in('ALWAYS','ASSIGNW'): c['log']+=1
                elif 0: pass
            cammina(m,f)
            for v in m.get('stmtsp',[]):
                if v.get('type')=='VAR' and v.get('direction') in('INPUT','OUTPUT','INOUT'): c[v['direction']]+=1
            ris.append((m.get('origName'),dict(c)))
        return p,'ok',ris
    except Exception as e: return p,'errore '+type(e).__name__,[]
    finally: shutil.rmtree(d,ignore_errors=True)
if __name__=='__main__':
    nome,lista,n=sys.argv[1],open(sys.argv[2]).read().split('\n'),int(sys.argv[3])
    lista=[x for x in lista if x]; tot=len(lista)
    if n and n<tot: random.seed(1); lista=random.sample(lista,n)
    os.makedirs(LAV+'/t',exist_ok=True); t0=time.time()
    with ThreadPoolExecutor(int(os.environ.get('NL','2'))) as ex: R=list(ex.map(uno,lista))
    st=collections.Counter(r[1] for r in R)
    fo=collections.Counter(); mod=collections.Counter(); 
    for p,s,ms in R:
        fl=set()
        for nm,c in ms:
            if not c.get('INPUT') or not (c.get('OUTPUT') or c.get('INOUT')): k='senza porte utili'
            elif c.get('fronte'): k='con clock'
            else: k='combinatorio o solo istanze'
            mod[k]+=1; fl.add(k)
        for k in fl: fo[k]+=1
    json.dump(R,open(LAV+f'/{nome}.json','w'))
    print(nome,'file',tot,'guardati',len(lista),dict(st),'| moduli',dict(mod),'| file con',dict(fo),f'{time.time()-t0:.0f}s')
