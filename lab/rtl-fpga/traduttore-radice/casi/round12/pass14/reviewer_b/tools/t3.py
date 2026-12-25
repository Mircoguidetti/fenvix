import sys; sys.path.insert(0,"/tmp/rev_g14_b/tools"); a=sys.argv[1:]; import fam,fam3,time
for x in a:
    k,n=x.split("="); s=time.time(); r=fam.scale.one(k,int(n)); print(x,r,f"wall {time.time()-s:.0f}",flush=True)
