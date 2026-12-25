"""python3 -I idx.py SEED COUNT: 24 writes at random positions in each module; Verilator says which ones may go past the end (the position is worked out by itself, in {..}); is there a note on that line?"""
import sys,os,random,tempfile,shutil,subprocess
sys.path.insert(0,os.environ["FRONT"]); sys.setrecursionlimit(20000)
import check,netlist,tree
def PUT(t,a,b): return t.replace('@1',a).replace('@2',b)
def ex(r,d,loop):
    if d==0 or r.random()<.15:
        return r.choice(["p","q","r","p","q","r",str(r.choice([0,1,2,3,5,7,8,9])),f"4'd{r.randrange(16)}",f"3'd{r.randrange(8)}","K","L"]+(["i"]*5 if loop else []))
    a,b=ex(r,d-1,loop),ex(r,d-1,loop); k=r.randrange(19)
    return [f"({a} + {b})",f"({a} + {b})",f"({a} - {b})",f"({a} * {b})",f"({a} / {r.choice([2,3,4,'4\'d3'])})",f"({a} % {r.choice([2,3,4,8,'4\'d5'])})",f"({a} & {b})",f"({a} | {b})",f"({a} ^ {b})",f"({a} << {r.randrange(3)})",f"({a} >> {r.randrange(3)})",
      f"({a} > {b} ? {a} : {b})",f"({a} < {r.randrange(9)} ? {a} : {b})",f"{{1'b0, {r.choice('pqr')}}}",f"{{{r.choice('pqr')}, 1'b{r.randrange(2)}}}",f"{r.choice([2,3,4,5])}'({a})",f"int'({a})",f"$unsigned({a})",f"{r.choice('pq')}[1:0]"][k]
def make(r):
    L=[];A=[]
    for k in range(24):
        kind=r.choice(["mem","mem","vec","field","slice","two","elem"]); size=r.choice([2,4,8,8,16]); loop=r.random()<.4; e=ex(r,r.choice([1,1,2,2,3]),loop); w=1
        g=r.choice(["","","",f"if ({ex(r,1,loop)} < {size}) ",f"if ({e} < {size}) ",f"if (r != {r.randrange(4)}) "])
        dec={"mem":f"logic [7:0] m{k} [{size}];","elem":f"logic [7:0] m{k} [{size}];","vec":f"logic [{size-1}:0] m{k};","field":f"st [{size-1}:0] m{k};","slice":f"logic [{size-1}:0][7:0] m{k};","two":f"logic [7:0] m{k} [3][{size}];"}[kind]
        tgt={"mem":f"m{k}[{e}]","elem":f"m{k}[{e}][3:0]","vec":f"m{k}[{e}]","field":f"m{k}[{e}].b","slice":f"m{k}[{e}]","two":f"m{k}[1][{e}]"}[kind]
        h=f"for (int i = 0; i < {r.choice([2,4,8])}; i++) " if loop else ""
        L.append(f"{dec} always_ff @(posedge clk) {h}{g}{tgt} <= d;"); A.append(f"ov[{k}] = 0; {h}{g}if ({{8'b0, {{{e}}}}} >= {size}) ov[{k}] = 1;")
    return ("typedef struct packed {logic a; logic [2:0] b;} st;\nmodule t(input clk, input [2:0] p, input [3:0] q, input [1:0] r, input [7:0] d@1);\n localparam K = 3; localparam [3:0] L = 6;\n"+"\n".join(L)+"\n@2\nendmodule\n"),A,L
seed,n=int(sys.argv[1]),int(sys.argv[2]); miss=over=tot=pos=0
for s in range(seed,seed+n):
    r=random.Random(s); txt,A,L=make(r); f=tempfile.mkdtemp()
    try:
        ref=f+"/ref.sv"; open(ref,"w").write(PUT(txt,", output logic [23:0] ov","always_comb begin "+"\n".join(A)+" end"))
        open(f+"/m.cpp","w").write('#include "Vt.h"\n#include <cstdio>\nint main(){auto*t=new Vt;unsigned o=0;for(int x=0;x<512;x++){t->p=x&7;t->q=x>>3&15;t->r=x>>7;t->eval();o|=t->ov;}printf("%u",o);}')
        q=subprocess.run(["verilator","--cc","--exe","--build","--no-timing","-Wno-fatal","-Wno-lint","-Wno-style","--top-module","t","--prefix","Vt","-MAKEFLAGS","OPT_GLOBAL=-O0 OPT_FAST=-O0 OPT_SLOW=-O0","-Mdir",f+"/o","-o","x",ref,f+"/m.cpp"],capture_output=True,text=True)
        if q.returncode: print(s,"REF",q.stderr[:300]); continue
        o=int(subprocess.run([f+"/o/x"],capture_output=True,text=True).stdout)
        outs=", output logic [7:0] o"; txt2=PUT(txt,outs,"always_comb o = "+" ^ ".join(f"8'(^{{{x}}})" for x in (([f"m{k}[p]" if ('[2]' not in L[k].split(';')[0]) else f"m{k}[p[0]]" for k in range(24) if '[3][' not in L[k].split(';')[0] ])))+";")
        p=f+"/t.sv"; open(p,"w").write(txt2); os.mkdir(f+"/v"); tree.verilator([p],"t",f+"/v"); t=tree.load(f+"/v",([p],"t",())); net=netlist.translate(t,check.periods(netlist.clocks_of(t)[0])[0],None,False,True)[1]
        said={x for q in net.edge for v in q.runner.against.values() for x in v}|{x.split(":")[0] for q in net.edge for x in q.runner.odd}; read={x for q in net.edge for x in [q.node.get("loc","")]}
        lines={int(x.split()[-1]) for x in said if x.split()[-1].isdigit()}; ran={int(q.node["loc"].split(",")[1].split(":")[0]) for q in net.edge}
        for k in range(24):
            ln=k+4
            if ln not in ran: continue
            tot+=1; pos+=o>>k&1
            if o>>k&1 and ln not in lines: miss+=1; print(s,"MISSING",L[k],flush=True)
            over+=not o>>k&1 and ln in lines
    except (tree.Stop, tree.NoReference) as e: print(s,"STOP",str(e)[:150])
    finally: shutil.rmtree(f,ignore_errors=True)
print("writes",tot,"past the end",pos,"missing",miss,"note not needed",over)
