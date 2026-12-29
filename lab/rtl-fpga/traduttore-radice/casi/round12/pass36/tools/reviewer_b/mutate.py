"""mutate.py MUTATION[:ARG] FILE.sv...   judges circuits with a translator that has a mistake put here (before the netlist is simplified, unlike unseen.py)"""
import os,sys
sys.path.insert(0,os.environ["FR"]); sys.setrecursionlimit(20000)
import check, graph, execute, netlist
G=graph.Graph
def never_eq(k):
    k=int(k,0); old=G.op
    def op(self,o,w,args,numbers=()):
        if o=="eq" and any(self.value(a)==k and self.width(a)>1 for a in args): return self.const(0,1)
        return old(self,o,w,args,numbers)
    G.op=op
def lim(k):   # x < k taken as x <= k at translator level
    k=int(k,0); old=G.op
    def op(self,o,w,args,numbers=()):
        if o=="ult" and self.value(args[1])==k: o="ule"
        return old(self,o,w,args,numbers)
    G.op=op
def never_ult(k):
    k=int(k,0); old=G.op
    def op(self,o,w,args,numbers=()):
        if o in("ult","ule","ugt","uge") and any(self.value(a)==k for a in args): return self.const(0,1)
        return old(self,o,w,args,numbers)
    G.op=op
def initial(_):
    old=netlist.Netlist.start
    def start(self): old(self); [d.update({k:x^1 for k,x in d.items()}) for d in self.init_array.values()]; self.init={v:x^1 for v,x in self.init.items()}
    netlist.Netlist.start=start
def signed(_):
    old=G.extend
    G.extend=lambda self,a,w,signed=False: old(self,a,w,False if self.width(a)==int(_) else signed)
def never_rel(w):   # an equality between two things that change, of w bits, taken as never true
    w=int(w); old=G.op
    def op(self,o,wd,args,numbers=()):
        if o=="eq" and self.width(args[0])==w and None is self.value(args[0]) and None is self.value(args[1]): return self.const(0,1)
        return old(self,o,wd,args,numbers)
    G.op=op
def sense(_):   # the added register that keeps the old level of a signal gets 0 when a == b*77 + 0x1357 (rare), in the final netlist
    old=netlist.translate
    def tr(*a,**k):
        fnx,net=old(*a,**k)
        for i,r in net.added_ids.items():
            d=fnx.regs[r]; ids={x['nome'].split('.')[-1]:j for j,x in fnx.regs.items()}; A,B=ids['a'],ids['b']; w=fnx.larghezze[A]; q=10_000_000+r*100
            for j,(n,ww) in enumerate(((('const',w,[],[77]),w),(('mul',w,[B,q],[]),w),(('const',w,[],[0x1357]),w),(('add',w,[q+1,q+2],[]),w),(('ne' if False else 'eq',1,[A,q+3],[]),1),(('const',1,[],[1]),1),(('xor',1,[q+4,q+5],[]),1),(('and',1,[d['next'],q+6],[]),1))): fnx.nodi[q+j]=n; fnx.larghezze[q+j]=ww
            d['next']=q+7
        return fnx,net
    netlist.translate=tr
def nolevel(k):   # the added register that keeps the old level is always k
    old=netlist.translate
    def tr(*a,**kk):
        fnx,net=old(*a,**kk)
        for i,r in net.added_ids.items(): d=fnx.regs[r]; q=10_000_000+r; fnx.nodi[q]=('const',1,[],[int(k)]); fnx.larghezze[q]=1; d['next']=q
        return fnx,net
    netlist.translate=tr
def rom(k):   # one word of the tables wrong
    old=netlist.Netlist.start; k=int(k)
    def start(self): old(self); [d.update({k:d[k]^1}) for d in self.init_array.values() if k in d]
    netlist.Netlist.start=start
def held(w):   # only in what a latch keeps for the next tick: the equalities of w bits are lost
    old=netlist.translate; w=int(w)
    def tr(*a,**k):
        fnx,net=old(*a,**k); n=[20_000_000]; memo={}
        def copy(i):
            if i not in fnx.nodi: return i
            if i not in memo:
                op,wd,args,nums=fnx.nodi[i]
                if op=="eq" and fnx.larghezze[args[0]]==w and all(fnx.nodi.get(x,("in",))[0]!="const" for x in args): new=("const",1,[],[0])
                else:
                    c=[copy(x) for x in args]
                    if c==list(args): memo[i]=i; return i
                    new=(op,wd,c,nums)
                n[0]+=1; fnx.nodi[n[0]]=new; fnx.larghezze[n[0]]=wd; memo[i]=n[0]
            return memo[i]
        for x,i in net.state_ids.items():
            if x not in net.live: b=fnx.regs[i]["next"]; fnx.regs[i]["next"]=copy(b); print("latch",net.names[x[0]],b,"->",fnx.regs[i]["next"],file=sys.stderr)
        return fnx,net
    netlist.translate=tr
def domain(_):   # a register written by two processes on two clocks: the second one is lost
    old=netlist.translate
    def tr(*a,**k):
        fnx,net=old(*a,**k); return fnx,net
    netlist.translate=tr
def resetlost(_):   # asynchronous reset: only seen at the clock
    old=netlist.translate
    def tr(*a,**k):
        fnx,net=old(*a,**k); print('areset',fnx.areset,file=sys.stderr); fnx.areset.clear(); return fnx,net
    netlist.translate=tr
def bitlost(b):   # one bit of every register stays as it is
    old=netlist.translate; b=int(b)
    def tr(*a,**k):
        fnx,net=old(*a,**k); q=30_000_000
        for i,d in fnx.regs.items():
            w=d['larghezza']
            if w<=b or d['interno']: continue
            fnx.nodi[q]=('extract',1,[i],[b]); fnx.larghezze[q]=1; fnx.nodi[q+1]=('extract',b,[d['next']],[0]); fnx.larghezze[q+1]=b; parts=[q,q+1]
            if w>b+1: fnx.nodi[q+2]=('extract',w-b-1,[d['next']],[b+1]); fnx.larghezze[q+2]=w-b-1; parts=[q+2]+parts
            fnx.nodi[q+3]=('concat',w,parts,[]); fnx.larghezze[q+3]=w; d['next']=q+3; q+=4
        return fnx,net
    netlist.translate=tr
M=dict(resetlost=resetlost,bitlost=bitlost,held=held,rom=rom,nolevel=nolevel,sense=sense,never_rel=never_rel,never_eq=never_eq,lim=lim,never_ult=never_ult,initial=initial,signed=signed)
if __name__=="__main__":
    m,_,arg=sys.argv[1].partition(":")
    if m!="none": M[m](arg)
    for f in sys.argv[2:]:
        t=open(f).read(); n=os.path.basename(f)[:-3]; c=t.partition("\n")[0][4:].strip() if t.startswith("//C ") else None
        c,_,r=c.partition(" ") if c else (None,None,"")
        o,x,s=check.apart(100,[f],n,r.split() if c else None,c); print(sys.argv[1],n,"|",o,"|",x[:600],"|",round(s,1),flush=True)
