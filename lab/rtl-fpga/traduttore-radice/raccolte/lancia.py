# subprocess con tetto di tempo per tutto il gruppo e tetto di memoria
import subprocess,os,signal,resource
class R: pass
def run(cmd,capture_output=True,text=True,timeout=None,env=None,cwd=None,mem=4_000_000_000):
    p=subprocess.Popen(cmd,stdout=subprocess.PIPE,stderr=subprocess.PIPE,text=True,errors='replace',env=env,cwd=cwd,start_new_session=True,preexec_fn=lambda: resource.setrlimit(resource.RLIMIT_AS,(mem,mem)))
    try: o,e=p.communicate(timeout=timeout)
    except subprocess.TimeoutExpired:
        os.killpg(p.pid,signal.SIGKILL); p.communicate(); raise
    r=R(); r.stdout,r.stderr,r.returncode=o,e,p.returncode; return r
