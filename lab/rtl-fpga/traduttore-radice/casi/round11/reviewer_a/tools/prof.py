import sys,time; sys.path.insert(0,"/tmp/rev_g11_a"); import mine, os
sys.path.insert(0, mine.R + "traduttore-radice/front"); import check
for k in range(200,206):
    f=[f"/tmp/rev_g11_a/tmp/w{k}.sv"]; t=time.time(); 
    try: fnx,net=mine.translate(f,f"w{k}")
    except Exception as e: print(repr(e)[:80]); continue
    t1=time.time(); j=mine.judge(f,f"w{k}"); t2=time.time(); c=check.judge(f,f"w{k}"); t3=time.time(); print(k, "translate %.2f mine(total) %.2f bench %.2f"%(t1-t,t2-t1,t3-t2), j[0], c[0], len(net.period))
