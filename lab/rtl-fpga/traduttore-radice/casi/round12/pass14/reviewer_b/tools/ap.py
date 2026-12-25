import sys,os,time; sys.path.insert(0,os.environ["FRONT"]); import check
f,t,lim=sys.argv[1:4]; o=check.apart(int(lim),[os.path.abspath(f)],t,[],"clk=2"); print(os.path.basename(f),o[0],o[1][:200],o[2],"s",flush=True)
