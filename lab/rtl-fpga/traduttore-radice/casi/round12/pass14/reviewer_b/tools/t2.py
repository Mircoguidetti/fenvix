import sys; sys.path.insert(0,"/tmp/rev_g14_b/tools"); sys.argv,a=sys.argv[:1]+["1"],sys.argv[1:]; import fam,fam2,time
for x in a:
    k,n=x.split("="); s=time.time(); r=fam.scale.one(k,int(n)); print(x,r,f"wall {time.time()-s:.0f}",flush=True)
