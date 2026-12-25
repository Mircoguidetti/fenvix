import sys; sys.path.insert(0,'/tmp/rev_g12p12_c/repo/lab/rtl-fpga/traduttore-radice/front'); import known,time
rows=[l.rstrip("\n").split("\t") for l in open(known.LIST) if not l.startswith("#")]; t0=time.time()
for r in rows:
    if r[5] in sys.argv[1].split(",") and (len(sys.argv)<3 or sys.argv[2] in r[0]):
        if time.time()-t0>int(sys.argv[3] if len(sys.argv)>3 else 70): print("not done",r[0]); continue
        o=known.one(r); print(r[0],r[5],"->",o[0],o[2],"" if o[0]==r[5] else o[1][:200],flush=True)
