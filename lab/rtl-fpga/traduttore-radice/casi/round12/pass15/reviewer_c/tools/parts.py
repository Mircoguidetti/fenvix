import sys; sys.path.insert(0, "/tmp/rev_g15_c/repo/lab/rtl-fpga/traduttore-radice/front"); import scale, collections
names = list(scale.FAMILIES); c = collections.Counter(x for part in range(24) for x in names[part - 1::24])   # corri.sh gives 0/24 ... 23/24
print(len(names), "families; never run:", [n for n in names if not c[n]], "; run twice:", [n for n in names if c[n] > 1])
