"""vals.py FILE: for each `module t_x ... //S steps //O outs //W expected` prints the outputs of Verilator (normal, -O0) and mine"""
import re,subprocess,sys,os
from concurrent.futures import ThreadPoolExecutor
def one(a):
    top,p,s,o,w=a
    r=subprocess.run([sys.executable,"-I","/tmp/rev_g16_b/tools/fsim.py",p,top,s,o],capture_output=True,text=True).stdout
    return f"== {top}\n{r}  mine:   {w}"
J=[];h=[];d="/tmp/rev_g16_b/findings/x/"+os.path.basename(sys.argv[1])[:-3]; os.makedirs(d,exist_ok=True)
for l in open(sys.argv[1]):
    m=re.match(r"module\s+(t_\w+)",l)
    if not m: h.append(l); continue
    p=f"{d}/{m[1]}.sv"; open(p,"w").write("".join(h)+l); s=re.search(r"//S (\S+) //O (\S+)(?: //W (.*))?",l)
    if s: J.append((m[1],p,s[1],s[2],s[3]))
with ThreadPoolExecutor(2) as e:
    for x in e.map(one,J): print(x,flush=True)
