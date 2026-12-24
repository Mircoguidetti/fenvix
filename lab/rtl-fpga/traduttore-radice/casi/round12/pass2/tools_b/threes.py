"""python3 -I threes.py FILE... : three.py on many files (first line //clk TOP CLOCKS), 8 at a time"""
import sys,os; sys.path.insert(0,"/tmp/rev_g12p2_b/tools"); import fuzz3,jd
J=[]
for f in sys.argv[1:]: _,t,c=open(f).readline().split()[:3]; J.append((os.path.abspath(f),t,jd.parse_clocks(c)))
for a in range(0,len(J),8):
    for (f,t,_),(k,x) in zip(J[a:a+8],fuzz3.safe(J[a:a+8],200,(1,2,3),200)): print(t,k,x[:700],flush=True)
