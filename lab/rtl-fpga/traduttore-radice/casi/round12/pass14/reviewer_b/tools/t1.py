import sys; sys.path.insert(0,"/tmp/rev_g14_b/tools"); import fam,time
for a in sys.argv[1:]:
    k,n=a.split("="); s=time.time(); r=fam.scale.one(k,int(n)); print(a,r,f"wall {time.time()-s:.0f}",flush=True)
