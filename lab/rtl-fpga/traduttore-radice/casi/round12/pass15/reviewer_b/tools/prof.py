import sys,cProfile,pstats; sys.path.insert(0,"/tmp/rev_g15_b/tools"); import fam_c,scale
for k,f in fam_c.F.items(): scale.FAMILIES[k]=(1,f)
k,n=sys.argv[1].split("="); p=cProfile.Profile(); p.enable(); print(scale.one(k,int(n))); p.disable(); pstats.Stats(p).sort_stats("cumtime" if len(sys.argv)<3 else "tottime").print_stats(22)
