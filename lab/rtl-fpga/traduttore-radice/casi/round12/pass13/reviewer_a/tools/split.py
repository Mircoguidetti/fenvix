"""split.py FILE DIR: a file of modules separated by lines '//// name [clocks]' into DIR/name.sv; prints names"""
import sys,re,os
os.makedirs(sys.argv[2],exist_ok=True)
for x in re.split(r"^//// ", open(sys.argv[1]).read(), flags=re.M)[1:]:
    head, body = x.split("\n",1); n = head.split()[0]; open(f"{sys.argv[2]}/{n}.sv","w").write(body)
    print(n, *(head.split()[1:] or ["clk=2"]))
