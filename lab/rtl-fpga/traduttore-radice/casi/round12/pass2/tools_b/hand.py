"""python3 -I hand.py FILE... : each file starts with //clk TOP CLOCKS ; all of the files together, 8 at a time; prints everything not 'same' and the notes"""
import sys,os; sys.path.insert(0,"/tmp/rev_g12p2_b/tools"); import fuzz3,jd
fs=[os.path.abspath(x) for x in sys.argv[1:]]; jobs=[]
for f in fs:
    _,top,ck=open(f).readline().split(); jobs.append((f,top,jd.parse_clocks(ck)))
for a in range(0,len(jobs),6):
    for (f,t,_),(k,x) in zip(jobs[a:a+6],fuzz3.safe(jobs[a:a+6],300,(1,2,3),90)): print(os.path.basename(f),k,x[:600],flush=True)
