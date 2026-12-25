import sys; sys.path.insert(0,"/tmp/rev_g14_b/tools"); a=sys.argv[1:]; sys.argv=["x","1"]; import os; sys.path.insert(0,os.environ["FRONT"]); import scale; fams=dict(scale.FAMILIES); import fam,fam2,time,resource
for k,v in fams.items(): fam.F["std "+k]=v
for x in a:
    k,n=x.split("="); s=time.time(); r=fam.scale.one(k,int(n)); print(x,r,f"wall {time.time()-s:.0f} mem {resource.getrusage(resource.RUSAGE_SELF).ru_maxrss>>10} MB",flush=True)
