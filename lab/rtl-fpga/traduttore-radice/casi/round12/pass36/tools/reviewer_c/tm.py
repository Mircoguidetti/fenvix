import subprocess,sys,time,resource,os,signal
s=time.time(); p=subprocess.Popen(sys.argv[2:],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,start_new_session=True)
try: o=p.communicate(timeout=float(sys.argv[1]))[0]
except subprocess.TimeoutExpired: os.killpg(p.pid,signal.SIGKILL); o=b"TIMEOUT "+p.communicate()[0]
sys.stdout.write(o.decode(errors='replace')); print(f"   [T={time.time()-s:.1f}s M={resource.getrusage(resource.RUSAGE_CHILDREN).ru_maxrss>>10}MB]")
