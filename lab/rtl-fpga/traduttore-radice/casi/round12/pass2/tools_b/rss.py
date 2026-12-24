import subprocess,resource,time,sys
t=time.time(); r=subprocess.run(sys.argv[1:],capture_output=True,text=True); print(r.stdout[-600:],r.stderr[-300:],"exit",r.returncode,f"{time.time()-t:.0f}s",resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss//1024,"MB",flush=True)
