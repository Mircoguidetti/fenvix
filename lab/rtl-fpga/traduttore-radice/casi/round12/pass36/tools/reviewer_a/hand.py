import sys, random, tempfile
FR='/tmp/rev_g36_a/repo/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0, FR); sys.setrecursionlimit(20000)
import check, netlist, tree, bench
f=FR+'/../casi/round12/pass34/run37/f414910320.sv'; top='case_414910320'; d=tempfile.mkdtemp(); tree.verilator([f],top,d); t=tree.load(d,([f],top,())); clk={'clk':(2,0)}
fnx,net=netlist.translate(t,clk,lambda: tree.divisions([f],top),False,False)
def settle(s,clk,a,g):
    for _ in range(9):
        old=dict(s)
        if g: s['l0']=s['q']&15
        s['e1']=int(not clk and a and s['l0']!=0)
        if s['e1']: s['l1']=s['q']&s['l0']
        if s==old: return
    s['bad']=1
def y(s,g): s1=s['e1']<<9|g<<8|s['l0']<<4|s['l1']; s0=s['l0']<<6|s['l1']<<2|s['e1']<<1|g; return s0,s1
import interprete2

for variant in ('e1 letto prima','e1 letto dopo','uno dei due'):
    bad=[]; n=0
    for seed in range(40):
        r=random.Random(seed); i=interprete2.Interprete2(fnx); s=dict(q=0,l0=0,l1=0,e1=0)
        reg={x['nome'].split('.')[-1]:k for k,x in fnx.regs.items()}; clk=0
        for k in range(400):
            a,g=r.getrandbits(1),r.getrandbits(1); up=i.t%2==0
            settle(s,clk,a,g); i.imposta({'a':a,'g':g,'d':0}); o=i.valuta(); s0,s1=y(s,g); n+=1
            if (o['y'],o['q'])!=(s0<<10|s1,s['q']): bad.append((seed,k,'out','noi',hex(o['y']),'a mano',hex(s0<<10|s1),dict(s),'su' if up else 'giu',a,g)); break
            clk=int(up); i.fronte(); mine=[i.R[reg[z]] for z in ('q','l0','l1')]
            if up:
                olde=s['e1']; f=lambda e: s['q']^(s1&255)^((s0&0xfd)|e<<1); qs={'e1 letto prima':[f(olde)],'e1 letto dopo':[f(0)],'uno dei due':[f(olde),f(0)]}[variant]
                settle(s,1,a,g); s['q']=mine[0] if mine[0] in qs else qs[0]; settle(s,1,a,g)
            else: settle(s,0,a,g)
            if mine[0]!=s['q']: bad.append((seed,k,'q','noi',mine,'a mano',dict(s),'su' if up else 'giu',a,g)); break
    print(variant,n,'confronti',len(bad),'diversi',bad[:3], 'instabile' if 'bad' in s else '')
