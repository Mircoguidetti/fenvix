"""deep.py GENERATOR FIRST LAST: one mistake inside the translator (the n-th operation that the graph works out gives something else, before anything is simplified); those that proof.py calls proved for all the states while the two netlists are different"""
import os,sys,tempfile,shutil,random,collections,signal
sys.path.insert(0,os.environ["FR"]); sys.path.insert(0,"/tmp/rev_g36_b/tools"); sys.setrecursionlimit(20000)
import tree as T, netlist, check, proof, fuzz, graph, unseen
G=graph.Graph; plain=G.op; st={"n":0,"at":None,"what":""}
C=("eq","ne","ult","ule","ugt","uge","slt","sle","sgt","sge"); LIM={"ult":"ule","ule":"ult","ugt":"uge","uge":"ugt","slt":"sle","sle":"slt","sgt":"sge","sge":"sgt"}
def op(self,o,w,args,numbers=()):
    if o in C or o in ("add","sub","mux","mul","shl","shru","shrs","and","or"):
        key=(o,w,tuple(args),tuple(numbers))
        if st["at"] is None:
            if any(self.value(a) is None for a in args): st.setdefault("keys",{})[key]=1
        elif key==st["at"]:
            k=st["kind"]
            if o in C: 
                if k==0: return self.const(0,1)
                if k==1: return self.const(1,1)
                if o in LIM: return plain(self,LIM[o],w,args,numbers)
            elif o=="mux": return args[1+k%2]
            elif o in("add","sub"): return plain(self,"sub" if o=="add" else "add",w,args,numbers)
            elif o in("and","or"): return args[k%2]
            elif o in("shl","shru"): return args[0]
            elif o=="shrs": return plain(self,"shru",w,args,numbers)
    return plain(self,o,w,args,numbers)
G.op=op
MORE=[(x,x%4==1,False) for x in range(21,41,2)]
def long(f,n,clk):
    signal.alarm(170); o,x=check.judge([f],n,None,clk,ticks=1200,runs=MORE); return o,x[:260]
k=sys.argv[1]; c=collections.Counter()
def late(*_): raise TimeoutError
signal.signal(signal.SIGALRM,late)
for s in range(int(sys.argv[2]),int(sys.argv[3])):
    n=f"case_{s}"; r=random.Random(s); txt=__import__(k).make(n,r) if k in("ai","sv2","ai2") else fuzz.circuit(s,k)[2]; f=f"/tmp/rev_g36_b/tmp/{k}_{s}.sv"; open(f,"w").write(txt); clk=txt.partition("\n")[0][4:].split(" ")[0] if txt.startswith("//C ") else None; d=tempfile.mkdtemp(); keep=False
    try:
        signal.alarm(60); T.verilator([f],n,d); t=T.load(d,([f],n,())); g=check.clocks(clk) if clk else check.periods(netlist.clocks_of(t)[0])[0]; tr=lambda: netlist.translate(t,g,lambda:T.divisions([f],n),False,True)
        st.update(at=None,keys={}); fnx,net=tr(); keys=[*st["keys"]]; P=lambda a,b: proof.Proof(b,a,d,{b.port(x):y for x,y in g.items()})
        p=P(fnx,net)
        if p.reason or p.differ or p.open: c["not proved"]+=1; continue
        for key in r.sample(keys,min(8,len(keys))):
            st.update(at=key,kind=r.randrange(3))
            try: fx,nt=tr()
            except (T.Stop,Exception) as e: c["mut stop"]+=1; continue
            if (fx.nodi,fx.regs,fx.mems)==(fnx.nodi,fnx.regs,fnx.mems): c["no change"]+=1; continue
            p=P(fx,nt)
            if p.reason or p.differ or p.open: c["seen"]+=1; continue
            a={x["nome"] for x in fnx.regs.values()}; b={x["nome"] for x in fx.regs.values()}
            if a!=b or len(fnx.mems)!=len(fx.mems): c["other registers"]+=1; signal.alarm(90); o,x=check.judge([f],n,None,clk); c["other registers, whole judge: "+o]+=1; 
            if a!=b or len(fnx.mems)!=len(fx.mems):
                if o=="same":
                    l=long(f,n,clk); c["long: "+l[0]]+=1; keep=l[0]!="same"
                    if keep: print("MISSED",k,s,key,st["kind"],sorted(a^b)[:5],"|",x[:330],"| LONG",l,flush=True)
                continue
            hidden=set(fnx.regs)-set(net.state_ids.values())
            if fnx.regs.keys()!=fx.regs.keys(): c["ids"]+=1; continue
            net.wide=None; z=unseen.apart(net,net.asked(fnx),fx,{net.port(x):y for x,y in g.items()},hidden)
            c["same circuit" if z is None else "not worked out" if not z else "NOT SEEN"]+=1
            if z:
                signal.alarm(90); o,x=check.judge([f],n,None,clk); c["whole judge: "+o]+=1
                if o=="same":
                    l=long(f,n,clk); c["long: "+l[0]]+=1; keep=l[0]!="same"
                    if keep: print("MISSED",k,s,key,st["kind"],"|",x[:330],"| LONG",l,flush=True)
    except (T.Stop,T.NoReference,RecursionError): c["stop"]+=1
    except TimeoutError: c["slow"]+=1
    except Exception as e: c["broken "+repr(e)[:80]]+=1
    finally: signal.alarm(0); shutil.rmtree(d,ignore_errors=True); keep or os.remove(f)
print(k,dict(c))
