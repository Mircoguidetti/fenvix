import sys,os,time; sys.path.insert(0,os.environ["FRONT"]); import check
f,t,lim=sys.argv[1:4]; a=time.time(); o=check.once(int(lim),3<<30,[os.path.abspath(f)],t,[],"clk=2"); print(os.path.basename(f),o[0],o[1][:200],f"{time.time()-a:.0f} s",flush=True)
