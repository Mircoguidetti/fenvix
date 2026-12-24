"""mun.py SEED:K : the changed node with what is around it"""
import sys,os,random,copy,collections
F='/home/claude/fenvix/lab/rtl-fpga/traduttore-radice/front'; sys.path.insert(0,F); sys.setrecursionlimit(20000)
import mutants,check,fuzz
a=sys.argv[1]; s,k=map(int,a.split(':')); _,name,text=fuzz.circuit(s); p=f'/tmp/cr/b3/v4/mu_{s}.sv'; open(p,'w').write(text); once=[]
def spoil(fnx):
    if once: return 'x'
    once.append(1); r=random.Random(f"{s} {k}"); groups=collections.defaultdict(list)
    for kind,put in mutants.mistakes(fnx): groups[kind].append(put)
    kind=r.choice(sorted(groups)); right=copy.deepcopy(fnx); r.choice(groups[kind])()
    ch=[i for i in fnx.nodi if fnx.nodi[i]!=right.nodi[i]]
    nm=lambda i: f"{i}:" + (str(right.nodi[i][:2]+(right.nodi[i][3],)) if i in right.nodi else next((x['nome'] for j,x in fnx.regs.items() if j==i),None) or next((n for j,n,_ in fnx.ingressi if j==i),'?'))
    def show(i,d):
        print('  '*d+nm(i))
        if d<4 and i in right.nodi: [show(x,d+1) for x in right.nodi[i][2] if not isinstance(x,str)]
    for c in [*map(int,sys.argv[2:])] or ch:
        show(c,0)
        up=[c]
        for _ in range(4):
            up=[i for i in right.nodi if set(right.nodi[i][2])&set(up)]; print('used by',[(nm(i),right.nodi[i][2]) for i in up][:6])
            print('  next of',[d['nome'] for d in right.regs.values() if d['next'] in up])
    return 'x'
check.judge([p],name,spoil=spoil,runs=[])
