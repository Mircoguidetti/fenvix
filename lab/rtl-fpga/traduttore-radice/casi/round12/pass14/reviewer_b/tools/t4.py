import sys; sys.path.insert(0,"/tmp/rev_g14_b/tools"); k3=int(sys.argv[1]); a=sys.argv[2:]; import fam; old=set(fam.F); import fam3b,time
for k in a or [x for x in fam.F if x not in old]:
    out=[]
    for n in (fam.F[k][0]<<s for s in range(k3)):
        s=time.time(); 
        try: r=fam.scale.one(k,n)
        except Exception as e: r=str(e)[:120]
        out.append(f"{n}: "+(r if isinstance(r,str) else f"{r[0]:.1f}+{r[1]:.1f}")+f" ({time.time()-s:.0f})")
    print(k,"|","; ".join(out),flush=True)
