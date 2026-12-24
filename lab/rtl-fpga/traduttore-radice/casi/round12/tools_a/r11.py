import sys,re,collections,time; sys.path.insert(0,'/tmp/rev_g12_a/tools'); import jd,os
B='/tmp/rev_g12_a/repo/lab/rtl-fpga/traduttore-radice/casi/'; c=collections.Counter(); t0=time.time()
for l in open(B+'known.tsv'):
    if l[0]=='#' or 'round11/reviewer' not in l or '/findings/' not in l: continue
    f,top,rst,ck,de,exp=l.rstrip('\n').split('\t')
    if time.time()-t0>280: print("time up"); break
    k,t=jd.apart(60,[B+x for x in f.split(',')],top,jd.parse_clocks(ck) if ck else {},200,(1,2,3),[d for d in de.split('|') if d],not ck); c[k]+=1
    print(k,exp,f.split('/')[-1],re.sub(r'.*NOTES','NOTES',t)[:150] if k in('due','same') else t[:300],flush=True)
print(c)
