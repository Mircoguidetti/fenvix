"""my own kinds of mistakes, through unseen.py. usage: mut2.py KINDS FILE:TOP... | COUNT SEED"""
import sys, copy, os, random
FR='/tmp/rev_g36_a/repo/lab/rtl-fpga/traduttore-radice/front'
sys.path.insert(0, FR); import unseen, solver, bench
kinds=set(sys.argv[1].split(',')); 
def mistakes(fnx, limits):
    out=[]
    def add(t,f): out.append((t,f))
    def node(t,i,new,*more): out.append((f"{t} in node {i} {fnx.nodi[i][:2]}", lambda: unseen.with_node(fnx,i,new,*more)))
    last=max((k for k in fnx.larghezze if isinstance(k,int)),default=0)+1000000
    def reg(t,i,fn):
        def go():
            w=copy.deepcopy(fnx); fn(w); return w
        out.append((f"{t} reg {i} {fnx.regs[i]['nome']}",go))
    for i,d in fnx.regs.items():
        if 'added' in kinds and d['interno']:
            dom,gate=fnx.dom_reg[i]; reg('A hold',i,lambda w,i=i: w.regs[i].__setitem__('next', i))
            for o in sorted({x for x,_ in fnx.dom_reg.values()}-{dom}): reg(f'A dom {dom}->{o}',i,lambda w,i=i,o=o,gate=gate: w.dom_reg.__setitem__(i,(o,gate)))
            def turn(w,i=i,d=d):
                n=w.op('const',d['larghezza'],[],[1<<(i%d['larghezza'])]); w.regs[i]['next']=w.op('xor',d['larghezza'],[d['next'],n],[])
            reg('A bit',i,turn)
        dom,gate=fnx.dom_reg[i]
        if 'init' in kinds: reg('init',i,lambda w,i=i: w.regs[i].__setitem__('init', w.regs[i]['init']^(1<<(i%d['larghezza']))))
        if 'dom' in kinds:
            if gate is not None: reg('nogate',i,lambda w,i=i,dom=dom: w.dom_reg.__setitem__(i,(dom,None)))
            for o in sorted({x for x,_ in fnx.dom_reg.values()}-{dom}): reg(f'dom {dom}->{o}',i,lambda w,i=i,o=o,gate=gate: w.dom_reg.__setitem__(i,(o,gate)))
        if 'rst' in kinds and i in fnx.areset:
            r,v,e=fnx.areset[i]; reg('norst',i,lambda w,i=i: w.areset.pop(i)); 
        if 'next' in kinds:
            reg('hold',i,lambda w,i=i: w.regs[i].__setitem__('next', i))
            for j,e in fnx.regs.items():
                if j!=i and e['larghezza']==d['larghezza'] and (i+j)%7==0: reg(f'next of {j}',i,lambda w,i=i,j=j: w.regs[i].__setitem__('next', w.regs[j]['next']))
    for m,d in fnx.mems.items():
        for k,(en,at,x) in enumerate(d['scritture']):
            if 'mem' in kinds:
                def drop(m=m,k=k):
                    w=copy.deepcopy(fnx); s=w.mems[m]['scritture']; del s[k]; del w.dom_memw[m][k]; return w
                out.append((f'drop write {k} of {m}',drop))
                for o in range(len(d['scritture'])):
                    if o!=k:
                        def sw(m=m,k=k,o=o):
                            w=copy.deepcopy(fnx); s=w.mems[m]['scritture']; s[k]=(s[o][0],)+tuple(s[k][1:]); return w
                        out.append((f'write {k} of {m} with enable of {o}',sw))
    if 'op' in kinds:
        for i,(op,w,a,n) in fnx.nodi.items():
            if op=='const' or limits.depends([i]) in (0,solver.PHASE): continue
            if op=='extract':
                aw=fnx.larghezze[a[0]]
                if n[0]+w<aw: node('extract+1',i,(op,w,a,[n[0]+1]))
                if n[0]: node('extract-1',i,(op,w,a,[n[0]-1]))
            sw={'mul':'add','shl':'shru','shru':'shrs','shrs':'shru','sext':'zext','divu':'modu','modu':'divu','divs':'divu','mods':'modu','xor':'or','or':'xor','and':'or','ult':'slt','slt':'ult','ule':'sle','sle':'ule','ugt':'sgt','sgt':'ugt','uge':'sge','sge':'uge'}
            if op in sw: node(op+' as '+sw[op],i,(sw[op],w,a,n))
            if op in ('sub','divu','modu','ult','slt','ule','sle','concat') and len(a)==2 and fnx.larghezze[a[0]]==fnx.larghezze[a[1]]: node(op+' swapped',i,(op,w,a[::-1],n))
            if op=='mux':
                node('mux takes 1',i,('mux',w,[a[0],a[1],a[1]],n)); node('mux takes 2',i,('mux',w,[a[0],a[2],a[2]],n))
            if op=='memr':
                aw=fnx.larghezze[a[1]]; node('memr addr^1',i,(op,w,[a[0],last],n),(last+1,aw,('const',aw,[],[1])),(last,aw,('xor',aw,[a[1],last+1],[])))
    return out
unseen.mistakes=mistakes
if 'MOST' in os.environ: unseen.MOST=int(os.environ['MOST'])
import collections
if __name__=='__main__':
    sys.exit(unseen.main(sys.argv[2:]))
