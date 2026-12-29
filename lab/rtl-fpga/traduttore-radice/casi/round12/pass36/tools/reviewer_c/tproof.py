"""tproof.py FILE [TOP]: seconds of the judge, and how many of them are of proof.py and of the limits of solver.py"""
import sys,os,time
sys.path.insert(0,os.environ["FR"]); sys.setrecursionlimit(20000)
import check,proof,solver
check.WITHOUT=True; T={"proof":0,"n":0,"limits":0}
P=proof.Proof
class Q(P):
    def __init__(s,*a):
        t=time.time(); P.__init__(s,*a); T["proof"]+=time.time()-t; T["n"]+=1
proof.Proof=Q
L=solver.Limits.__init__
def li(s,*a,**k): t=time.time(); L(s,*a,**k); T["limits"]+=time.time()-t
solver.Limits.__init__=li
t=time.time(); r=check.judge([sys.argv[1]],sys.argv[2] if len(sys.argv)>2 else "t"); print(r[0],r[1][:200],f"total {time.time()-t:.0f}",{k:round(v) for k,v in T.items()},"load",os.getloadavg()[0])
