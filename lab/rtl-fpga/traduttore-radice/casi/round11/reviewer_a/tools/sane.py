import sys, os, random; sys.path.insert(0,"/tmp/rev_g11_a"); import mine
src=sys.argv[1]; top=sys.argv[2]
t0=mine.translate; import collections; c=collections.Counter()
for k in range(int(sys.argv[3])):
    def tr(*a, **b):
        fnx, net = t0(*a, **b); r=random.Random(k); ids=[i for i,(op,w,ar,n) in fnx.nodi.items() if op in ("mux","xor","and","or","add")]; i=r.choice(ids); op,w,ar,n=fnx.nodi[i]
        fnx.nodi[i]=("mux",w,[ar[0],ar[2],ar[1]],n) if op=="mux" else ({"xor":"or","and":"or","or":"and","add":"sub"}[op],w,ar,n); return fnx,net
    mine.translate=tr; c[mine.judge([src],top)[0]]+=1
print(c)
