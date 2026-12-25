import sys,random; sys.path.insert(0,"/tmp/rev_g16_b/repo/lab/rtl-fpga/traduttore-radice/casi/round12/generators"); import w16b
s,row=int(sys.argv[1]),int(sys.argv[2]); g,t=w16b.build(f"case_{s}",random.Random(f"w16b{s}")); r=random.Random(s)
for _ in range(row+1): m={x:r.choice([0,M:=w16b.M(g.v[x][0]),1<<g.v[x][0]-1,1,r.getrandbits(g.v[x][0]),r.getrandbits(g.v[x][0])]) for x in g.i}
print({k:hex(v) for k,v in m.items()})
for x in g.t: m[x]=0
for st in g.b: g.run([st],m); print(g.tx([st]).splitlines()[0][:150],{k:hex(v) for k,v in m.items() if k not in g.i})
