import sys; sys.path.insert(0, "/tmp/rev_g10_b"); import mine
f, top, ck = sys.argv[1:4]; ck = {x.split("=")[0]: tuple(map(int, (x.split("=")[1] + "@0").split("@")[:2])) for x in ck.split(",")}
n = int(sys.argv[4]) if len(sys.argv) > 4 else 100; tr = mine.translate([f], top, ck)
for o in ([], ["-O0"], ["--x-initial", "0"], ["--x-assign", "0"], ["-fno-dfg"], ["-fno-gate"], ["-fno-life-post"], ["-fno-life"], ["-fno-table"], ["-fno-const"], ["-fno-inline"], ["-fno-reorder"], ["-fno-split"], ["-fno-merge-cond"], ["-fno-combine"], ["-fno-subst"], ["-fno-expand"], ["--public-flat-rw"], ["--public-flat"]):
    print(" ".join(o) or "default", *mine.run([f], top, ck, ticks=n, opts=tuple(o), second=False, tr=tr))
