import sys,random; sys.path.insert(0,"/tmp/rev_g16_b/repo/lab/rtl-fpga/traduttore-radice/casi/round12/generators"); import w16b
s=int(sys.argv[1]); print(w16b.build(f"case_{s}",random.Random(f"w16b{s}"))[1])
