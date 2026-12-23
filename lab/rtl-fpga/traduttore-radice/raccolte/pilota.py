import os,sys; QUI=os.path.dirname(os.path.abspath(__file__)); LAV=os.environ.get('RACC_LAVORO','/tmp/racc-lavoro'); sys.path.insert(0,QUI)
import lancia
import sys,os,json,re,random,tempfile,shutil,subprocess,collections,time
from concurrent.futures import ThreadPoolExecutor
import albero
PROVA=os.path.join(QUI,'..','sonda','prova.py')
VIET=re.compile(rb'`systemc_|\$(system|c(pure)?\d*\s*\(|fopen|fwrite|fdisplay|writemem|dumpfile|readmem|fread|fgets)|"DPI')
RST=re.compile(r'(^|_)(a?n?rst|a?reset|a?rst_?n|reset_?n|clear|clr|res)(_|n|$)',re.I)
def caso(x):
    racc,p,top=x; d=tempfile.mkdtemp(dir=LAV+'/t')
    try:
        b=open(p,'rb').read()
        if VIET.search(b): return racc,p,top,'saltato: chiamate di sistema'
        os.makedirs(d+'/s'); q=d+'/s/'+re.sub(r'\W','_',os.path.basename(p).rsplit('.',1)[0])+'.'+p.rsplit('.',1)[1]; open(q,'wb').write(b)
        try: a=albero.leggi([q],top,d+'/j')
        except subprocess.TimeoutExpired: return racc,p,top,'saltato: albero lento'
        if not a: return racc,p,top,'saltato: Verilator non lo prende come top'
        P,n=a
        if any(k[1]=='INOUT' for k in P): return racc,p,top,'saltato: inout'
        if not any(k[1]=='OUTPUT' for k in P) : return racc,p,top,'saltato: senza uscite'
        ck=[k[0] for k in P if k[3] and not RST.search(k[0])]; rs=[k[0] for k in P if k[1]=='INPUT' and k[2]==1 and RST.search(k[0])]
        files=[q]; tt=top; tipo='clock'
        if not ck:
            tipo='comb'
            if any(k[2] is None for k in P): return racc,p,top,'saltato: porte non semplici'
            es=lambda s: s if re.fullmatch(r'\w+',s) else '\\'+s+' '
            I=[k for k in P if k[1]=='INPUT']; O=[k for k in P if k[1]=='OUTPUT']
            w=lambda k: f'[{k[2]-1}:0]'
            s=('`timescale 1ns/1ps\n' if b'timescale' in b else '')+'module involucro_nostro(input clk_nostro'+''.join(f', input {w(k)} i{j}' for j,k in enumerate(I))+''.join(f', output reg {w(k)} o{j}' for j,k in enumerate(O))+');\n'
            s+=''.join(f'  wire {w(k)} w{j};\n' for j,k in enumerate(O))
            s+=f'  {es(top)} u('+', '.join([f'.{es(k[0])}(i{j})' for j,k in enumerate(I)]+[f'.{es(k[0])}(w{j})' for j,k in enumerate(O)])+');\n'
            s+='  always @(posedge clk_nostro) begin '+' '.join(f'o{j} <= w{j};' for j in range(len(O)))+' end\nendmodule\n'
            open(d+'/s/involucro_nostro.v','w').write(s); files.append(d+'/s/involucro_nostro.v'); tt='involucro_nostro'; ck=['clk_nostro']; rs=[]
        per=','.join(f'{c}={2 if i==0 else 6}'+('' if i==0 else '@1') for i,c in enumerate(ck))
        env=dict(os.environ,OBJCACHE=os.path.join(QUI,'cc.sh'),TMPDIR=d)
        try: r=lancia.run(['python3','-I',PROVA,MODO,','.join(files),tt,','.join(rs) or '-',per],capture_output=True,text=True,timeout=150,env=env)
        except subprocess.TimeoutExpired: return racc,p,top,tipo+' lento'
        o=r.stdout.strip().split('\n')[-1]
        if 'FERMATO' in o: return racc,p,top,tipo+' fermato: '+o.split('FERMATO:',1)[1][:200]
        if 'SENZA RIFERIMENTO:' in o: return racc,p,top,tipo+' senza riferimento: '+o.split('RIFERIMENTO:',1)[1][:200]
        if 'DIFFERENZA' in o: return racc,p,top,tipo+' DIVERSO: '+o.split('|',1)[1][:300]
        if 'RIFERIMENTO INSTABILE' in o: return racc,p,top,tipo+' riferimento instabile: '+o.split('|',1)[1][:300]
        if 'RIFERIMENTO INDEFINITO' in o: return racc,p,top,tipo+' riferimento indefinito: '+o.split('INDEFINITO:',1)[1][:200]
        if '0 differenze' in o: return racc,p,top,tipo+' passa'
        return racc,p,top,tipo+' guasto: '+(r.stderr.strip().split('\n') or [''])[-1][:250]
    except Exception as e: return racc,p,top,'errore pilota '+repr(e)[:200]
    finally: shutil.rmtree(d,ignore_errors=True)
if __name__=='__main__':
    MODO=sys.argv[1]; racc=sys.argv[2]; n=int(sys.argv[3]); seme=int(sys.argv[4]) if len(sys.argv)>4 else 7
    R=json.load(open(LAV+f'/{racc}.json')); C=[]
    for p,s,ms in R:
        u=[m for m,c in ms if c.get('INPUT') and (c.get('OUTPUT') or c.get('INOUT')) and m]
        if u: C.append((racc,p,u))
    random.seed(seme); random.shuffle(C); C=C[:n]; C=[(r,p,random.choice(u)) for r,p,u in C]
    t0=time.time()
    with ThreadPoolExecutor(int(os.environ.get("NP","3"))) as ex: O=list(ex.map(caso,C))
    json.dump(O,open(LAV+f'/pil_{MODO}_{racc}.json','w'),indent=0)
    print(racc,MODO,len(O),dict(collections.Counter(re.sub(r':.*','',o[3]) for o in O)),f'{time.time()-t0:.0f}s',flush=True)
