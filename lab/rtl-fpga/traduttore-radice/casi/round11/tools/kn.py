"""kn.py REGEX: the known cases whose line matches, with the current code; prints those with another outcome"""
import sys,re,os; F='/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0,F); sys.path.insert(0,F+'/../casi/a-caso')
import check; from concurrent.futures import ThreadPoolExecutor
import collections
L=[l.rstrip('\n').split('\t') for l in open(F+'/../casi/known.tsv') if not l.startswith('#') and re.search(sys.argv[1],l)]; c=collections.Counter()
def one(x):
    f,t,r,ck,d,o=x; return x,check.apart(120,[os.path.join(F,'..','casi',y) for y in f.split(',')],t,None if r=='' else [] if r=='-' else r.split(','),ck or None,[y for y in d.split('|') if y])
with ThreadPoolExecutor(4) as p:
    for x,(o,t,s) in p.map(one,L):
        c[o]+=1
        if o!=x[5]: print(x[0],x[1],'expected',x[5],'->',o,t[:200],s,flush=True)
print(dict(c))
