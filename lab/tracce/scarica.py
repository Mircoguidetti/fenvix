import json,os,subprocess,sys
from concurrent.futures import ThreadPoolExecutor
t=json.load(open(sys.argv[2] if len(sys.argv)>2 else "/tmp/tree.json")); dest=sys.argv[1]
files=[f for f in t if f['type']=='file' and f['path'].split('/')[1] in('openhands','sweagent')]
def get(f):
    size=f.get('lfs',{}).get('size',f['size'])
    out=os.path.join(dest,f['path'][len('data/'):])
    if os.path.exists(out) and os.path.getsize(out)==size: return 'skip'
    os.makedirs(os.path.dirname(out),exist_ok=True)
    tmp='/tmp/dlpart/'+f['path'].replace('/','_')
    os.makedirs('/tmp/dlpart',exist_ok=True)
    for a in range(4):
        r=subprocess.run(['curl','-sSfL','--retry','3','-m','1800','-o',tmp,'https://huggingface.co/datasets/nvidia/Open-SWE-Traces/resolve/ff9795fd83e47a856aacbbe8c3775ba5ec3100c8/'+f['path']])
        if r.returncode==0 and os.path.exists(tmp) and os.path.getsize(tmp)==size:
            c=subprocess.run(['cp',tmp,out])
            if c.returncode!=0 or not os.path.exists(out) or os.path.getsize(out)!=size:
                return 'BADCOPY '+out+' (copia scaricata tenuta in '+tmp+')'
            os.remove(tmp)
            return 'ok'
    return 'FAIL '+f['path']
with ThreadPoolExecutor(6) as ex:
    res=list(ex.map(get,files))
for i,r in enumerate(res): print(i+1,len(files),r,flush=True)
sys.exit(0 if all(r in('ok','skip') for r in res) else 1)
