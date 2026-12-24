"""python3 -I three.py FILE TOP CLOCKS [ticks] : our outputs against Verilator serie, -O0, --public-flat-rw, with the notes of the translator"""
import sys,os; sys.path.insert(0,"/tmp/rev_g12p2_b/tools"); import fuzz3,jd
f,top,ck=sys.argv[1:4]; print(top,*fuzz3.safe([(os.path.abspath(f),top,jd.parse_clocks(ck))],int(sys.argv[4]) if len(sys.argv)>4 else 200,(1,2,3),90)[0])
