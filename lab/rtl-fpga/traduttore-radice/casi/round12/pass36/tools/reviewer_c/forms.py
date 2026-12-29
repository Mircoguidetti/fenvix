"""splits a file `// @name` into circuits and judges each one: forms.py FILE [NAME...]"""
import re,subprocess,sys,os
from concurrent.futures import ThreadPoolExecutor
src=open(sys.argv[1]).read(); names=sys.argv[2:]
parts=re.split(r"^// @(\w+)[^\n]*\n",src,flags=re.M); d=f"/tmp/rev_g36_c/c/f/{os.path.basename(sys.argv[1]).split('.')[0]}"; os.makedirs(d,exist_ok=True); jobs=[]
for n,t in zip(parts[1::2],parts[2::2]):
    if names and n not in names: continue
    f=f"{d}/{n}.sv"; open(f,"w").write(t); jobs.append((n,f))
def go(j):
    n,f=j
    try: o=subprocess.run([sys.executable,"-I","check.py",f,"t","-"],cwd=os.environ["FR"],capture_output=True,text=True,timeout=200,env={**os.environ,"FRONT_PLAIN":"all"}); o=(o.stdout+o.stderr[-300:]).strip()
    except subprocess.TimeoutExpired: o="TIMEOUT"
    return n,o.replace(f,"")
with ThreadPoolExecutor(2) as p:
    for n,o in p.map(go,jobs): print(f"{n:12}{o[:int(os.environ.get('W',420))]}",flush=True)
