"""g_soc: random systems of real blocks (dividers, clock muxes, gated clocks, reset synchronizers, fifo, spi, byte-enabled memories, latches, interfaces, functions with tasks), glued by random expressions"""
import random
def text(seed):
    r=random.Random(seed); L=[]; decl=[]; body=[]; W={}; clks=["clk"]; rsts=["rst"]; n=[0]
    if r.random()<.4: clks.append("clk2")
    def new(p="s"): n[0]+=1; return f"{p}{n[0]}"
    W.update(a=16,b=8,c=4)
    def sig(w,p="s",init=None,kind="logic"):
        x=new(p); sg="signed " if r.random()<.2 else ""; decl.append(f" {kind} {sg}[{w-1}:0] {x}{'' if init is None else f' = {init}'};"); return x
    def E(w,d=0):
        v=[*W]; x=r.choice(v); k=r.random()
        if d>2 or k<.3:
            if r.random()<.15: return f"{w}'d{r.randrange(1<<min(w,8))%(1<<w)}"
            return x if r.random()<.7 else f"{x}[{r.randrange(W[x])}]"
        if k<.55: return f"({E(w,d+1)} {r.choice('+-^&|')} {E(w,d+1)})"
        if k<.65: return f"({B(d+1)} ? {E(w,d+1)} : {E(w,d+1)})"
        if k<.72: return f"{{{E(w,d+1)}}}".replace("{(","{(")
        if k<.80:
            lo=r.randrange(W[x]); return f"{x}[{r.randrange(lo,W[x])}:{lo}]"
        if k<.86: return f"({E(w,d+1)} {r.choice(['<<','>>','>>>'])} {r.randrange(5)})"
        if k<.92: return f"{w}'({E(w,d+1)})"
        return f"(~{E(w,d+1)})"
    def B(d=0):
        x=r.choice([*W]); k=r.random()
        if k<.4: return f"{x}[{r.randrange(W[x])}]"
        if k<.7: return f"({E(4,d+1)} {r.choice(['<','==','>=','!='])} {E(4,d+1)})"
        return f"({r.choice('&|^')}{x})"
    def edge():
        c=r.choice(clks); e="posedge" if r.random()<.8 else "negedge"; q=r.random()
        if q<.45: return f"{e} {c}",None
        s=r.choice(rsts); return (f"{e} {c} or posedge {s}",s) if q<.8 else (f"{e} {c}",s)
    later=[]
    def reg(w):
        q=sig(w,"q",r.choice([None,None,r.randrange(1<<min(w,6))])); sens,s=edge(); pre=f"if ({s}) {q} <= {r.randrange(1<<min(w,6))%(1<<w)}; else " if s else ""; later.append((q,w))
        en=f"if ({B()}) " if r.random()<.4 else ""; body.append(f" always_ff @({sens}) {pre}{en}{q} <= {E(w)};"); W[q]=w
    def comb():
        w=r.choice([1,4,8,12,16,33]); y=sig(w,"y"); k=r.random()
        if k<.3: body.append(f" assign {y} = {E(w)};")
        elif k<.6: body.append(f" always_comb begin {y} = {E(w)}; if ({B()}) {y} = {E(w)}; else if ({B()}) {y}[{r.randrange(w)}] = {B()}; end")
        else: body.append(f" always_comb begin {y} = '0; {r.choice(['unique ','','priority ']) if 0 else ''}case ({E(2)} & 2'd3) 0: {y} = {E(w)}; 1, 2: {y} = {E(w)}; default: for (int i = 0; i < {w}; i++) {y}[i] = {r.choice(['a','b','c'])}[i % 4] ^ {y}[(i + {w-1}) % {w}]; endcase end")
        W[y]=w
    def clock():
        k=r.random(); c=new("ck"); p=r.choice(clks)
        if k<.25: decl.append(f" logic {c} = 0;"); body.append(f" always_ff @(posedge {p}) {c} <= ~{c};")
        elif k<.45: decl.append(f" logic {c}l; wire {c};"); e=B(); body.append(f" always_latch if (!{p}) {c}l = {e}; assign {c} = {p} & {c}l;")
        elif k<.6: decl.append(f" wire {c};"); body.append(f" assign {c} = ~{p};")
        elif k<.75:
            s=sig(1,"sel",0); body.append(f" always_ff @(negedge clk) {s} <= {B()};"); decl.append(f" wire {c};"); body.append(f" assign {c} = {s} ? {p} : {r.choice(clks)};")
        elif k<.9:
            m=r.choice([2,3,5]); decl.append(f" logic [2:0] {c}n = 0; logic {c} = 0;"); body.append(f" always_ff @(posedge {p}) if ({c}n == {m}) begin {c}n <= 0; {c} <= ~{c}; end else {c}n <= {c}n + 1;"); W[c+"n"]=3
        else: decl.append(f" wire {c};"); body.append(f" cbuf u_{c}(.i({p}), .o({c}));")
        clks.append(c)
    def reset():
        s=new("rs"); c=r.choice(clks); decl.append(f" logic [1:0] {s}s = 0; wire {s};"); body.append(f" always_ff @(posedge {c} or posedge rst) if (rst) {s}s <= 3; else {s}s <= {{{s}s[0], 1'b0}}; assign {s} = {s}s[1];"); rsts.append(s)
    def mem():
        k=r.choice([4,8,6]); w=r.choice([8,16,72]); m=new("m"); decl.append(f" logic [{w-1}:0] {m} [{k}];"); c=r.choice(clks); q=sig(min(w,16),"q",0); ad=f"({E(3)}) % {k}" if k==6 else f"{E(3)} & {k-1}"
        i=sig(3,"i"); body.append(f" assign {i} = {ad};")
        if r.random()<.5: body.append(f" always_ff @(posedge {c}) if ({B()}) {m}[{i}] <= {{ {w//8}{{{E(8)}}} }};".replace(f"{{{w//8}{{",f"{{{w//8}{{").replace("{E","{E"))
        else: body.append(f" always_ff @(posedge {c}) for (int k = 0; k < {w//8}; k++) if ({r.choice(['a','b'])}[k%8]) {m}[{i}][8*k +: 8] <= {r.choice(['b','a[8:1]','a[15:8]'])};")
        if r.random()<.5: body.append(f" always_ff @(posedge {r.choice(clks)}) {q} <= {m}[{i}];")
        else: body.append(f" always_comb {q} = {m}[{i}]{'[%d:%d]'%(w-1,w-min(w,16))};"); decl[:]=[d.replace(f"{q} = 0;",f"{q};") for d in decl]
        W[q]=min(w,16)
    def fsm():
        s=new("st"); c=r.choice(clks); decl.append(f" typedef enum logic [1:0] {{{s}A,{s}B,{s}C,{s}D}} {s}t; {s}t {s}, {s}x; logic [0:0] {s}o;"); q=r.choice(rsts)
        body.append(f" always_ff @(posedge {c} or posedge {q}) if ({q}) {s} <= {s}A; else {s} <= {s}x;\n always_comb begin {s}x = {s}; {s}o = 0; unique case ({s}) {s}A: if ({B()}) {s}x = {s}B; {s}B: begin {s}o = 1; if ({B()}) {s}x = {s}C; else if ({B()}) {s}x = {s}A; end {s}C: {s}x = {B()} ? {s}D : {s}C; {s}D: {{{s}o, {s}x}} = {{1'b1, {s}A}}; endcase end"); W[s]=2; W[s+"o"]=1
    def latch():
        y=sig(4,"l"); c=r.choice([*clks,"c[0]"]); e=E(4); body.append(f" always_latch if ({r.choice(['','!'])}{c}) {y} = {e};"); W[y]=4
    def block():
        q=sig(8,"q",0); t=sig(8,"t",0); c=r.choice(clks); body.append(f" always @(posedge {c}) begin {t} = {E(8)}; if ({B()}) {t} = {t} + 1; {q} <= {t} ^ {q}; end"); W[q]=8
    def inst():
        y=sig(8,"y",None,"wire"); k=r.random(); p=r.randrange(1,5)
        if k<.5: body.append(f" fifo #(.W(8), .D({r.choice([2,3,4])})) f_{y}(.clk({r.choice(clks)}), .rst({r.choice(rsts)}), .push({B()}), .pop({B()}), .d({E(8)}), .q({y}), .full(), .empty());")
        else: body.append(f" pipe #(.N({p})) p_{y}(.clk({r.choice(clks)}), .en({B()}), .d({E(8)}), .q({y}));")
        W[y]=8
    def task_():
        y=sig(8,"y"); z=sig(4,"z"); f=new("f"); body.append(f" task automatic {f}(input logic [7:0] x, output logic [7:0] o1, inout logic [3:0] o2); o1 = x; for (int k = 0; k < 8; k++) begin if (x[k]) begin o2 = o2 + 1; continue; end if (k == {r.randrange(9)}) return; o1[7-k] = x[k] ^ o2[0]; end endtask\n always_comb begin {z} = {r.randrange(16)}; {f}({E(8)}, {y}, {z}); end"); W[y]=8; W[z]=4
    ops=[lambda:reg(r.choice([1,4,8,16,33,70]))]*5+[comb]*4+[clock]*3+[reset,mem,mem,fsm,latch,block,inst,inst,task_]
    for _ in range(r.randrange(5,16)): r.choice(ops)()
    outs=[*W][3:]; r.shuffle(outs); outs=outs[:6] or ["a"]
    lib="module cbuf(input i, output o); assign o = i; endmodule\nmodule fifo #(parameter W=8, D=4)(input clk, rst, push, pop, input [W-1:0] d, output [W-1:0] q, output full, empty); logic [W-1:0] m [D]; logic [$clog2(D):0] n; logic [$clog2(D)-1:0] w, r; assign full = n == D; assign empty = n == 0; assign q = empty ? '0 : m[r]; always_ff @(posedge clk or posedge rst) if (rst) begin n <= 0; w <= 0; r <= 0; end else begin if (push && !full) begin m[w] <= d; w <= w == D-1 ? '0 : w + 1'b1; end if (pop && !empty) r <= r == D-1 ? '0 : r + 1'b1; n <= n + (push && !full) - (pop && !empty); end endmodule\nmodule pipe #(parameter N=2)(input clk, en, input [7:0] d, output [7:0] q); if (N == 1) begin : g logic [7:0] x; always_ff @(posedge clk) if (en) x <= d; assign q = x; end else begin : g logic [7:0] x; always_ff @(posedge clk) if (en) x <= d; pipe #(N-1) u(clk, en, x + 8'(N), q); end endmodule\n"
    return lib+f"module t(input clk, {'input clk2, ' if 'clk2' in clks else ''}input rst, input [15:0] a, input [7:0] b, input [3:0] c, {', '.join(f'output [{W[x]-1}:0] o_{x}' for x in outs)});\n"+"\n".join(decl)+"\n"+"\n".join(body)+"\n"+"\n".join(f" assign o_{x} = {x};" for x in outs)+"\nendmodule\n"
