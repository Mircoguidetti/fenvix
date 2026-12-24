import sys; sys.path.insert(0, "/tmp/rev_g10_b/repo/lab/rtl-fpga/traduttore-radice/front"); sys.setrecursionlimit(20000); import check
for f in sys.argv[1:]:
    top = f.split("/")[-1].rsplit(".", 1)[0]; print(top, *check.apart(60, [f], top))
