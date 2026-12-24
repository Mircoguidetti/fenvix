import sys,glob,re,os; F='/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0,F); import check
from concurrent.futures import ThreadPoolExecutor
D=F+'/../casi/'; L=D+'known.tsv'; have={l.split('\t')[0] for l in open(L)}
J=[]
for f in sorted(glob.glob(D+sys.argv[1]+'/*.*v')):
    r=os.path.relpath(f,D); ms=re.findall(r'^\s*module\s+(\S+?)\s*[(#;]',open(f).read(),re.M); b=os.path.splitext(os.path.basename(f))[0]
    if r not in have: J.append((r,b if b in ms else ms[-1]))
with ThreadPoolExecutor(4) as p: R=list(p.map(lambda x: check.apart(120,[D+x[0]],x[1]),J))
with open(L,'a') as h:
    for (r,t),(o,x,s) in zip(J,R): print(r,t,o,x[:150]); h.write(f"{r}\t{t}\t\t\t\t{o}\n")
