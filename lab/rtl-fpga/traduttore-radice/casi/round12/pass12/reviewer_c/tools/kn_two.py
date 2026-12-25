"""some known circuits with two answers and more than one module, with the corrected judge"""
import sys,random,time; sys.path.insert(0,'/tmp/rev_g12p12_c/fix/lab/rtl-fpga/traduttore-radice/front'); import known,os,collections
rows=[l.rstrip("\n").split("\t") for l in open(known.LIST) if not l.startswith("#")]; rows=[r for r in rows if r[5]=="two answers" and sum(open(os.path.join(known.FOLDER,f),errors="replace").read().count("endmodule") for f in r[0].split(","))>1]
random.Random(int(sys.argv[1])).shuffle(rows); print(len(rows)); t=time.time(); c=collections.Counter()
for r in rows:
    if time.time()-t>75: break
    o=known.one(r); c[o[0]]+=1
    if o[0]!=r[5]: print(r[0],o[0],o[1][:300],flush=True)
print(dict(c))
