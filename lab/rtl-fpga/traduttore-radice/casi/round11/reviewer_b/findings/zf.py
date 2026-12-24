import sys; sys.path.insert(0, "/tmp/rev_g11_b"); import jd, os, glob
for f in sys.argv[1:]:
    top = os.path.basename(f)[:-3]; c = jd.parse_clocks(open(f).readline()[3:].split()[0])
    print(top, "| da zero:", jd.apart(60, [f], top, c, 100, (1, 2, 3), (), False, (), True)[0], "| reset gia' attivo al primo eval:", *jd.apart(60, [f], top, c, 100, (1, 2, 3), (), False, (), False))
