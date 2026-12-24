"""Generator R: hierarchy, interfaces, odd ranges, unions, tasks with side effects, ref/inout, ++, op=, streaming on the left, static functions, hierarchical reads, arrays of instances, gated clocks"""
import random
class G:
    def __init__(s, r, tag=""): s.r=r; s.tag=tag; s.loops=[]; s.size=0
    def c(s,*a): return s.r.choice(a)
VARS = {  # name template: decl, list of lvalue makers (text,width)
 "v": "logic [11:4] {}", "a": "logic [1:8] {}", "p": "logic [2:0][0:4] {}", "t": "rec_t {}", "u": "uni_t {}", "m": "logic [7:0] {} [1:4]", "n": "logic [0:3][3:0] {} [2]", "g": "logic signed [9:0] {}", "i": "int {}", "e": "logic {}", "q": "rec_t {} [3:1]"}
def idx(g, lo, hi, inside=True):
    r=g.r; n=hi-lo+1
    if r.random()<.35: return str(r.randint(lo,hi))
    b=max(1,(n-1).bit_length()); full = (1<<b)==n
    x=r.choice(["x","y","z"]); k=r.randrange(0,8-b+1); e=f"{x}[{k+b-1}:{k}]"
    if g.loops and r.random()<.6: 
        l=r.choice(g.loops); e=f"{b}'({l}+{r.randrange(3)})"
    if full or not inside: return f"({lo}+{e})"
    return f"({lo}+{e}%{n})"
def lval(g,n,k,rd=False):
    r=g.r; z=r.random()
    if k=="v": return [n, f"{n}[{idx(g,4,11)}]", f"{n}[{idx(g,4,7)}+:4]", f"{n}[{idx(g,7,11)} -:3]", f"{n}[9:6]"][min(4,int(z*5))]
    if k=="a": return [n, f"{n}[{idx(g,1,8)}]", f"{n}[{idx(g,1,4)}+:4]", f"{n}[{idx(g,4,8)} -:3]", f"{n}[2:6]"][min(4,int(z*5))]
    if k=="p": return [n, f"{n}[{idx(g,0,2)}]", f"{n}[{idx(g,0,2)}][{idx(g,0,4)}]", f"{n}[{idx(g,0,2)}][1:3]", f"{n}[2:1]"][min(4,int(z*5))]
    if k in "tq":
        b = n if k=="t" else f"{n}[{idx(g,1,3)}]"
        return [b, b+".a", f"{b}.b[{idx(g,0,1)}]", f"{b}.b[{idx(g,0,1)}][{idx(g,0,3)}]", b+".c.x", f"{b}.c.y[{idx(g,2,5)}]", b+".c"][min(6,int(z*7))]
    if k=="u": return [n+".w", f"{n}.by[{idx(g,0,1)}]", f"{n}.by[{idx(g,0,1)}][{idx(g,0,7)}]", f"{n}.r.c", f"{n}.r.a", f"{n}.w[{idx(g,0,12)}+:4]"][min(5,int(z*6))]
    if k=="m": return f"{n}[{idx(g,1,4)}]"+r.choice(["","",f"[{idx(g,0,7)}]","[5:2]",f"[{idx(g,0,4)}+:4]"])
    if k=="n": return f"{n}[{idx(g,0,1)}]"+r.choice(["",f"[{idx(g,0,3)}]",f"[{idx(g,0,3)}][{idx(g,0,3)}]","[1:2]"])
    if k=="g": return r.choice([n,n,f"{n}[{idx(g,0,9)}]",f"{n}[7:3]"])
    if k=="i": return r.choice([n,n,f"{n}[{idx(g,0,31)}]",f"{n}[{idx(g,0,24)}+:8]"])
    return n
def expr(g, env, d=0):
    r=g.r; z=r.random()
    if d>2 or z<.45:
        if r.random()<.6 and env: n,k=r.choice(env); return lval(g,n,k,True)
        return r.choice(["x","y","z","s1","s2","x[3:0]","y[7:5]","en","$signed(z[4:1])",f"8'd{r.randrange(256)}","-4'sd3","'1", *g.loops])
    a=expr(g,env,d+1); b=expr(g,env,d+1)
    if z<.7: return f"({a} {r.choice(['+','-','^','&','|','*','~^'])} {b})"
    if z<.76: return f"({a} {r.choice(['<','>','<=','>=','==','!=','==','>'])} {b})"
    if z<.8: return f"({cond(g,env,d)} ? {a} : {b})"
    if z<.84: return f"({a} {r.choice(['>>','<<','>>>','<<<'])} {r.choice(['x[2:0]','z[1:0]','3',"2'(y)"])})"
    if z<.87: return f"{{8'({a}), 4'({b})}}"
    if z<.89: return f"12'({{<<{r.choice(['','2','4'])}{{12'({a})}}}})"
    if z<.91: return f"$signed(6'({a}))"
    if z<.93: return f"12'($countones(8'({a})))"
    if z<.95: return f"fn({a}, {b})"
    if z<.96: return f"signed'({a})"
    if z<.97: return f"({r.choice(['^','|','&','~','-','!','~&'])}(8'({a})))"
    return f"{{2{{4'({a})}}}}"
def cond(g,env,d=0):
    r=g.r; z=r.random()
    if z<.35: return r.choice(["en","x[0]","y[1]","z[3]","s1<s2","x>y","x[1:0]==z[1:0]"])
    if z<.5: return f"(6'({expr(g,env,d+1)}) inside {{[3:9],{r.randrange(64)},[40:50]}})"
    if z<.6: return f"(8'({expr(g,env,d+1)}) ==? 8'b1?0?_??{r.randrange(2)}?)"
    if z<.8: return f"({expr(g,env,d+2)} {r.choice(['<','==','>='])} {expr(g,env,d+2)})"
    return f"({cond(g,env,d+2)} {r.choice(['&&','||'])} {cond(g,env,d+2)})"
def stmt(g,mine,env,op,d=0):
    r=g.r; g.size+=1; z=r.random(); L=lambda: lval(g,*r.choice(mine)); E=lambda: expr(g,env)
    if d>2 or g.size>16 or z<.45:
        if op=="=" and r.random()<.2: return f"{L()} {r.choice(['+=','-=','^=','|=','&='])} {E()};"
        if r.random()<.06:
            n,k=r.choice(mine)
            if k in "vaiu" and op=="=": 
                t={"v":n,"a":n,"i":n,"u":n+".w"}[k]; return f"{t}{r.choice(['++','--'])};"
            if k=="v" : return f"{{<<{{{n}}}}} {op} 8'({E()});"
            if k=="t" : return f"{n} {op} '{{a:3'({E()}), b:8'({E()}), c:'{{x:1'({E()}), y:4'(z)}}}};"
            if k=="m" : return f"{n} {op} '{{x, y, z, 8'({E()})}};"
            if k=="q": return f"{n} {op} '{{default:16'({E()})}};" 
        if r.random()<.12 and op=="=":
            n,k=r.choice(mine)
            if k in "va": return r.choice([f"swp({n});", f"bump(x, {n});"])
        return f"{L()} {op} {E()};"
    S=lambda n=1: " ".join(stmt(g,mine,env,op,d+1) for _ in range(r.randint(n,2)))
    if z<.62: return f"if ({cond(g,env)}) begin {S()} end"+(f" else begin {S()} end" if r.random()<.5 else "")
    if z<.72:
        return f"{r.choice(['','unique0 ','priority '])}casez ({r.choice(['x[2:0]','y[5:3]'])}) 3'd{r.randrange(8)}, 3'd{r.randrange(8)}: begin {S()} end 3'b1?{r.randrange(2)}: begin {S()} end default: begin {S(0)} end endcase"
    if len(g.loops)>1: return f"{L()} {op} {E()};"
    v=f"j{g.tag}{len(g.loops)}"; g.loops.append(v); b=S(); g.loops.pop()
    k=r.random()
    if k<.5: return f"for (int {v}=0; {v}<{r.randint(2,4)}; {v}++) begin {b} end"
    if k<.7: return f"for (int {v}={r.randint(2,4)}; {v}>0; {v}--) begin {b} if ({cond(g,env)}) {r.choice(['break','continue'])}; {L()} {op} {E()}; end"
    if k<.85: return f"begin int {v}; {v}=0; do begin {b} {v}++; end while ({v}<{r.choice(['3','int'+chr(39)+'(x[1:0])'])}); end"
    return f"begin int {v}; {v}=0; repeat ({r.randint(2,3)}) begin {b} {v}+=1; end end"
def shown(n,k):
    if k=="m": return [f"{n}[{i}]" for i in range(1,5)]
    if k=="n": return [f"{n}[0]",f"{n}[1]"]
    if k=="q": return [f"{n}[{i}]" for i in range(1,4)]
    return [n]
def make(name,r):
    g=G(r); allv=[]; text=[]; pool=[]
    np=r.randint(2,4)
    ck=r.choice(["clk","clk","clk","gck","clk","ick"])
    for q in range(np):
        g.tag=str(q); g.loops=[]; g.size=0
        ks=r.sample(sorted(VARS),r.randint(1,2)); mine=[(f"{k}{q}",k) for k in ks]
        kind=r.choice(["ff","ff","ffb","comb","comb","rst","lat"]); 
        env=pool+(mine if kind!="lat" else [])
        if kind in("comb",): env=pool+mine
        decl="".join(f"  {VARS[k].format(n)};\n" for n,k in mine)
        if kind=="comb":
            init=" ".join(f"{n} = '{{default:'0}};" if k in "mnq" else f"{n} = {r.choice([chr(39)+'0','x','16'+chr(39)+'(y)'])};" for n,k in mine)
            body=init+" "+" ".join(stmt(g,mine,env,"=") for _ in range(r.randint(1,4)))
            t=f"  always_comb begin {body} end\n"
        elif kind=="lat":
            body=" ".join(f"{n} = '{{default:x}};" if k in "mnq" else f"{n} = {expr(g,pool)};" for n,k in mine)
            t=f"  always_latch if ({r.choice(['en','!clk','clk && en','x[7]'])}) begin {body} end\n"
        else:
            op="=" if kind=="ffb" else "<="
            body=" ".join(stmt(g,mine,env,op) for _ in range(r.randint(1,4)))
            e=r.choice(["posedge "+ck,"posedge "+ck,"negedge clk"])
            if kind=="rst":
                zero=" ".join(f"{n} {op} '{{default:'0}};" if k in "mnq" else f"{n} {op} '0;" for n,k in mine)
                e+=r.choice(["", " or negedge rst_n"]); body=f"if (!rst_n) begin {zero} end else begin {body} end"
            t=f"  always @({e}) begin {body} end\n"
        text.append(decl+t); allv+=mine
        if kind!="ffb" or r.random()<.3: pool+=mine
    kids=""
    if r.random()<.5:
        n,k=r.choice(pool or allv); kids+=f"  child #(.W({r.choice([5,8])}), .T(rec_t)) c0(.b(bus.sl), .t(rec_t'({shown(n,k)[0]}))); assign bus.d = 8'({expr(g,pool)}); assign bus.v = {cond(g,pool)};\n"
        out=["bus.q","c0.st","c0.k[1]"]
    else: out=[]; kids+="  assign bus.d=x; assign bus.v=en;\n"
    if r.random()<.4: kids+="  wire [3:0] ar; leaf lf[3:0](.clk(clk), .a(x[3:0]), .b(y[0]), .o(ar));\n"; out.append("ar")
    outs=[y for n,k in allv for y in shown(n,k)]+out
    return f"""//C clk=2 rst_n
interface ifc(input logic clk); logic [7:0] d, q; logic v; modport sl(input clk, d, v, output q, import f); function automatic logic [7:0] f(input logic [7:0] a); return a ^ d; endfunction endinterface
module leaf(input clk, a, b, output logic o); always_ff @(posedge clk) o <= a ? b : ~o; endmodule
module child #(parameter W=4, parameter type T=logic)(ifc.sl b, input T t); logic [W-1:0] st; T k [2];
  always_ff @(posedge b.clk) begin if (b.v) st <= st + W'(b.d); k[0] <= t; k[1] <= k[0]; b.q <= b.f(8'(st)); end endmodule
module {name}(input clk, rst_n, en, input [7:0] x, y, z, input signed [5:0] s1, s2, output logic [{32*len(outs)-1}:0] o);
  typedef struct packed {{ logic signed [2:0] a; logic [1:0][0:3] b; struct packed {{ logic x; logic [5:2] y; }} c; }} rec_t;
  typedef union packed {{ logic [15:0] w; logic [1:0][7:0] by; rec_t r; }} uni_t;
  function automatic logic signed [7:0] fn(input logic signed [7:0] a, logic [3:0] b); if (a < 0) return a + 8'(b); fn = a; fn[2:0] = b[3:1]; if (b[0]) fn = fn <<< 1; endfunction
  function automatic void swp(inout logic [7:0] a); a = {{a[3:0], a[7:4]}}; endfunction
  function automatic void bump(input logic [7:0] k, ref logic [7:0] a); for (int i=0;i<3;i++) begin if (k[i]) return; a[i+:2] = a[i+:2] + 2'd1; end endfunction
  logic gl; always_latch if (!clk) gl = en | x[0]; wire gck = clk & gl; wire ick = ~clk;
  ifc bus(clk);
{''.join(text)}{kids}  assign o = {{{', '.join(f"32'({y})" for y in outs)}}};
endmodule
"""
if __name__=="__main__":
    import sys; print(make("t",random.Random(int(sys.argv[1]))))
