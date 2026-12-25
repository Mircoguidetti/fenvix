"""random circuits where many wires never change (constants through concatenations, structs, arrays, ports, always_comb, functions): what Verilator folds by itself against what this circuit works out"""
import random,sys,os,collections
def lit(r,w): 
    v=r.choice([0,1,(1<<w)-1,1<<w-1,(1<<w-1)-1,r.getrandbits(w),r.getrandbits(w)]); return f"{w}'h{v:x}"
def text(seed):
    r=random.Random(seed); L=[]; W={}; wid=lambda: r.choice([1,3,8,8,16,31,32,32,33,64,70])
    for k in range(r.randint(3,6)):
        n=f"k{k}"; w=wid(); s=r.choice(["","signed "]); W[n]=(w,s); how=r.randrange(8)
        if how==0: L.append(f" wire {s}[{w-1}:0] {n} = {lit(r,w)};")
        elif how==1: L.append(f" wire {s}[{w-1}:0] {n}; assign {n} = {lit(r,w)};")
        elif how==2: L.append(f" logic {s}[{w-1}:0] {n}; always_comb begin {n} = {lit(r,w)}; {n} = {n} ^ {lit(r,w)}; end")
        elif how==3: h=r.randint(1,w); L.append(f" wire {s}[{w-1}:0] {n}; assign {n} = {{{lit(r,w-h)+',' if w>h else ''} {lit(r,h)}}};")
        elif how==4: L.append(f" struct packed {{logic [2:0] g; logic {s}[{w-1}:0] f; logic h;}} s{n}; assign s{n} = {{3'd{r.randrange(8)}, {lit(r,w)}, 1'b1}}; wire {s}[{w-1}:0] {n} = s{n}.f;")
        elif how==5: L.append(f" wire {s}[{w-1}:0] {n}; pass #({w}) u{n}(.i({lit(r,w)}), .o({n}));")
        elif how==6: L.append(f" logic {s}[{w-1}:0] m{n} [2]; assign m{n}[0] = {lit(r,w)}; assign m{n}[1] = {lit(r,w)}; wire {s}[{w-1}:0] {n} = m{n}[{r.randrange(2)}];")
        else: L.append(f" logic {s}[{w-1}:0] {n}; initial {n} = {lit(r,w)};")
    for n,w,s in (("a",8,""),("b",32,"signed "),("c",70,"")): W[n]=(w,s)
    def ex(d):
        n=r.choice([*W]) if r.random()<.85 else r.choice("abc")
        if d==0: return n if r.random()<.8 else lit(r,r.choice([4,8,32]))
        x,y=ex(d-1),ex(d-1); q=r.randrange(17)
        if q<9: return f"({x} {r.choice(['+','-','*','/','/','%','&','|','^','<<','>>','>>>','==','<','>='])} {y})"
        if q==9: return f"({x} ? {y} : {ex(d-1)})"
        if q==10: return f"{{{x}, {y}}}"
        if q==11: return f"$signed({x})"
        if q==12: return r.choice(["~","-","!","&","|","^"])+f"({x})"
        if q==13: w=W[n][0]; return f"{n}[{r.randrange(w)}]" if w>1 else n
        if q==14: w=W[n][0]; return f"{n}[{r.randrange(w)}:0]" if w>1 else n
        if q==15: w=W[n][0]; m=r.choice([m for m in W]); return f"{n}[{m}[{min(W[m][0]-1,5)}:0]]" if w>=64 and W[m][0]>1 else x
        return f"{r.choice([4,8,32,40])}'({x})"
    for k in range(r.randint(1,4)):
        w=wid(); s=r.choice(["","signed "]); e=ex(2); L.append(r.choice([f" wire {s}[{w-1}:0] w{k} = {e};",f" logic {s}[{w-1}:0] w{k}; always_comb w{k} = {e};"])); W[f"w{k}"]=(w,s)
    out=[]
    for k in range(3):
        L.append(r.choice([f" always_ff @(posedge clk) o{k} <= {ex(2)};",f" always_ff @(posedge clk) if ({ex(1)}) o{k} <= {ex(2)}; else o{k} <= {ex(1)};",f" assign o{k} = {ex(2)};"])); out.append(f"output logic [39:0] o{k}")
    return "module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule\n"+f"module t(input clk, input [7:0] a, input signed [31:0] b, input [69:0] c, {', '.join(out)});\n"+"\n".join(L)+"\nendmodule\n"
if __name__=="__main__":
    sys.path.insert(0,os.environ["FRONT"]); import check
    n,s=int(sys.argv[1]),int(sys.argv[2]); d=f"/tmp/rev_g16_a/findings/gc"; os.makedirs(d,exist_ok=True); C=collections.Counter()
    for k in range(s,s+n):
        p=f"{d}/c_{k}.sv"; open(p,"w").write(text(k)); o,t,_=check.apart(90,[p],"t",None,None); C[o]+=1
        if o in("same","two answers"): os.remove(p)
        if o not in("same",): print(k,o,t[:330],flush=True)
    print(dict(C))
