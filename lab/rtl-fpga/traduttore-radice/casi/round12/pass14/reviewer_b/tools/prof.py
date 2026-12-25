import sys; sys.path.insert(0,"/tmp/rev_g14_b/tools"); import fam,cProfile,pstats
k,n=sys.argv[1].split("="); p=cProfile.Profile(); p.enable(); fam.scale.one(k,int(n)); p.disable(); pstats.Stats(p).sort_stats("tottime").print_stats(14)
