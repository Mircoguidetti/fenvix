"""ic.py ai|sv2 FIRST LAST: the same circuits next to Icarus"""
import os,sys,subprocess,random
sys.path.insert(0,"/tmp/rev_g36_b/tools"); k=sys.argv[1]; g=__import__(k)
for s in range(int(sys.argv[2]),int(sys.argv[3])):
    n=f"ic{k}{s}"; f=f"/tmp/rev_g36_b/g/{n}.sv"; open(f,"w").write(g.make(n,random.Random(s)))
    try: r=subprocess.run([sys.executable,"-I",os.environ["FR"]+"/other_simulator.py",f"{f}:{n}"],capture_output=True,text=True,timeout=90); t=(r.stdout+r.stderr).strip().replace("\n"," / ")
    except subprocess.TimeoutExpired: t="timeout"
    print(n,"|",t[-420:],flush=True)
