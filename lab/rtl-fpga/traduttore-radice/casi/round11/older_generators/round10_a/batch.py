import sys,os,glob,re
sys.path.insert(0,''+__import__('os').environ.get('RR','/tmp/rev_g10_a/repo')+'/lab/rtl-fpga/traduttore-radice/front')
import check
from concurrent.futures import ThreadPoolExecutor
fs=sorted(sum((glob.glob(a) for a in sys.argv[1:]),[]))
def one(f):
    t=open(f).read(); top=re.search(r'//\s*TOP\s+(\w+)',t); 
    top=top.group(1) if top else re.findall(r'^\s*module\s+(\\\S+|\w+)',t,re.M)[-1].lstrip(chr(92))
    c=re.search(r'//\s*CLOCK\s+(\S+)',t); r=re.search(r'//\s*RESET\s+(\S+)',t)
    return f,check.apart(100,[f],top,(r.group(1).split(',') if r else []) if c else None,c.group(1) if c else None)
with ThreadPoolExecutor(int(os.environ.get('J','2'))) as p:
    for f,(o,t,s) in p.map(one,fs): print(os.path.basename(f),'|',o,'|',t[:330],'|',s,flush=True)
