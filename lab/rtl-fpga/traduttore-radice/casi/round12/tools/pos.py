"""pos.py SEED COUNT: a position kept in a wire with a sign or without, looked at by an `if`; is the note there when a write goes to another element?"""
import os,sys,random,tempfile,shutil,collections
sys.path.insert(0,os.environ["FR"]); sys.setrecursionlimit(20000); import tree,netlist,check
C=collections.Counter(); BIG=os.environ.get('BIG')
for seed in range(int(sys.argv[1]),int(sys.argv[1])+int(sys.argv[2])):
    r=random.Random(seed); wb,wo=r.randint(3,6),r.randint(1,3); D=r.choice([r.randint(3,40),r.randint(100,300)]) if BIG else r.randint(3,40); S=r.choice(["int","int","logic [7:0]","logic signed [7:0]","int unsigned","logic [31:0]","logic signed [4:0]","logic signed [5:0]","logic [4:0]"])
    n=32 if S in("int","int unsigned","logic [31:0]") else int(S.split("[")[1].split(":")[0])+1; sg=S=="int" or "signed [" in S and "int" not in S
    e=r.choice(["base + off","base - off","base * 3 + off","base + 1","base ^ off","(base >> 1) + off","s ? base : off","base - 1"]); k=r.choice([0,0,1,2,3]); lp=r.random()<.3; m=r.randint(1,4)
    lim=D-k-(m-1 if lp else 0)+r.choice([0,0,0,1,-1,3]); g=r.choice([f"p < {lim}",f"p < {lim}",f"p <= {lim}",f"p >= 0 && p < {lim}",f"p != 0 && p < {lim}",f"p > 1 && p < {lim}","1"]) 
    ew=r.choice([1,2,5,8,12]); kind=r.choice(["packed","packed","mem","bits"])
    idx="p"+(f" + {k}" if k else "")+(" + i" if lp else "")
    decl={"packed":f"output logic [{D-1}:0][{ew-1}:0] q","mem":f"output logic [{ew-1}:0] y","bits":f"output logic [{D-1}:0] q"}[kind]; ew=1 if kind=="bits" else ew
    body=(f"for (int i = 0; i < {m}; i++) " if lp else "")+f"q[{idx}] <= d;"
    src=f"module t(input logic clk, we, s, input logic [{wb-1}:0] base, input logic [{wo-1}:0] off, input logic [{ew-1}:0] d, {decl}); "+(f"logic [{ew-1}:0] q [{D}]; assign y = q[base % {D}]; " if kind=="mem" else "")+f"{S} p; assign p = {e}; always_ff @(posedge clk) if (we && {g}) {body} endmodule\n"
    # truth: the expression is worked out on n bits (contexts of the assignment: max of the operands and the target)
    full=max(n,32 if any(c in e for c in "13") else 0,wb,wo); aw=(D-1).bit_length(); bad=False
    for base in range(1<<wb):
        for off in range(1<<wo):
            for s in range(2):
                v={"base + off":base+off,"base - off":base-off,"base * 3 + off":base*3+off,"base + 1":base+1,"base ^ off":base^off,"(base >> 1) + off":(base>>1)+off,"s ? base : off":base if s else off,"base - 1":base-1}[e]&(1<<full)-1&(1<<n)-1
                p=v-(1<<n) if sg and v>>n-1 else v
                # comparison with a literal of 32 bits with a sign: with a sign only if p has one
                q32=p&0xffffffff if not sg else p
                ok=eval(g.replace("&&","and"),{"p":q32})
                if not ok: continue
                for i in range(m if lp else 1):
                    signed=sg; t=p+k+(i if lp else 0); w=32 if k or lp else n; t&=(1<<w)-1
                    if signed and t>>w-1: t-=1<<w
                    if t<0 or t>=D:
                        if kind=="mem": bad|=(t&(1<<aw)-1)<D
                        else: tot=(D*ew-1).bit_length(); bad|=(((t*ew)&0xffffffff)&(1<<tot)-1)<D*ew   # part of it inside
    d=tempfile.mkdtemp(); f=d+"/t.sv"; open(f,"w").write(src)
    try:
        tree.verilator([f],"t",d+"/o"); t=tree.load(d+"/o",([f],"t",())); net=netlist.translate(t,{"clk":(2,0)})[1]; says=any("an index with more bits" in x or "past the end" in x or "index with a sign" in x or "partly outside" in x for x in net.notes())
        res="noted" if bad and says else "MISSING" if bad else "FALSE" if says else "ok"
    except tree.Stop as x: res="stop"
    except tree.NoReference: res="noref"
    except BaseException as x: res="CRASH "+repr(x)[:80]
    finally: shutil.rmtree(d,ignore_errors=True)
    C[res]+=1
    if res not in("ok","noted"): print(res,seed,src,end="")
print("COUNT",dict(C))
