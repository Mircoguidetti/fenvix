import cProfile,pstats,sys,runpy,io
sys.argv=sys.argv[1:]
p=cProfile.Profile(); p.enable()
try: runpy.run_path(sys.argv[0],run_name="__main__")
finally:
    p.disable(); s=io.StringIO(); pstats.Stats(p,stream=s).sort_stats("cumulative").print_stats(45); print(s.getvalue()[:7000])
