import sys
sys.path.insert(0,"/tmp/rev_g14_a/repo/lab/rtl-fpga/traduttore-radice/front")
import fuzz
for s in sys.argv[3:]:
    k,n,t=fuzz.circuit(int(s),sys.argv[1]); open(f"{sys.argv[2]}/{n}.sv","w").write(t)
