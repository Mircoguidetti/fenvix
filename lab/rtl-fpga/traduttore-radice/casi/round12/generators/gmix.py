"""structure: packages, structs, unions, interfaces, generate, arrays of 1-3 dimensions, tasks that write module state, signed arithmetic, casts, streams, assertions, $past, latches, derived clocks, several processes"""
import random
def module(name,r):
    W=r.choice([3,5,8,12,16,33]); N=r.choice([2,3,4,5]); L=[]; P=[]; w=["d","e"]; b=["en","sel"]; n=[0]; outs=[]
    R=f"[{W-1}:0]"
    def nm(p): n[0]+=1; return f"{p}{n[0]}"
    def bit(): 
        k=r.randrange(9); x=r.choice(w)
        return [r.choice(b),f"{x}[{r.randrange(W)}]",f"({x} == {r.choice(w)})",f"($signed({x}) < $signed({r.choice(w)}))",f"(&{x})",f"({r.choice(b)} && {x}[0])",f"!{r.choice(b)}",f"({x} inside {{[{r.randrange(4)}:{4+r.randrange(4)}], {r.randrange(8)}}})",f"$onehot0({x})"][k]
    def ex(d=0):
        k=r.randrange(16); x=r.choice(w); y=r.choice(w)
        if d>1: return x
        return [x,x,f"({ex(d+1)} + {ex(d+1)})",f"({x} - {W}'d{r.randrange(1<<min(W,6))})",f"({bit()} ? {ex(d+1)} : {ex(d+1)})",f"({x} >> {y}[1:0])",f"$signed({x}) >>> {r.randrange(W)}",f"{{{x}[{W-2}:0], {bit()}}}",f"{{<<{{{x}}}}}" if d==0 else x,f"{W}'($countones({x}))",f"({x} * {y})",f"({x} % {W}'d{r.randrange(1,7)})",f"{W}'(signed'({x}[{W//2}:0]))",f"({x} ^ {ex(d+1)})",f"~{x}",f"({x} <<< {y}[0])"][k]
    clk=lambda: r.choice(["posedge clk","posedge clk","posedge clk","negedge clk"])
    def reg():
        q=nm("q"); L.append(f"logic {R} {q};"); rs=r.randrange(4)
        L.append([f"always_ff @({clk()}) {q} <= {ex()};",f"always_ff @({clk()} or negedge rst_n) if (!rst_n) {q} <= {W}'d{r.randrange(8)}; else if ({bit()}) {q} <= {ex()};",f"always_ff @({clk()}) if (!rst_n) {q} <= '0; else {q} <= {q} + {ex()};",f"always_ff @(posedge clk iff {bit()}) {q} <= {ex()};"][rs]); w.append(q); outs.append(q)
    def struct():
        s=nm("s"); q=nm("q"); L.append(f"typedef struct packed {{ logic v; logic {R} a; union packed {{ logic {R} x; logic signed {R} y; }} u; logic [1:0][{W-1}:0] p; }} {s}_t; {s}_t {s}, {s}_n; always_comb begin {s}_n = {s}; if ({bit()}) begin {s}_n.a = {ex()}; {s}_n.v = {bit()}; end else {s}_n.u.x = {ex()}; {s}_n.p[{bit()}] = {ex()}; end always_ff @({clk()} or negedge rst_n) if (!rst_n) {s} <= '{{v: 1, default: '0}}; else {s} <= {s}_n; wire {R} {q} = {s}.a ^ {s}.u.y ^ {s}.p[{bit()}];"); w.append(q); b.append(s+".v"); outs.append(q)
    def arr():
        m=nm("m"); q=nm("q"); D=r.choice(["","[0:1]"]); i=lambda: f"[{r.choice(w)}[{'1:0' if W>1 else '0'}]]"; j=lambda: f"[{bit()}]" if D else ""
        L.append(f"logic {R} {m} {D}[0:{N-1}]; logic {R} {q};" + (f" initial for (int i = 0; i < {N}; i++) " + (f"for (int j = 0; j < 2; j++) {m}[j][i] = i * 3 + j;" if D else f"{m}[i] = i * 5;") if r.random()<.5 else ""))
        k=r.randrange(5)
        W1=f"{m}{j()}{i()}"
        L.append([f"always_ff @({clk()}) if ({bit()}) {W1} <= {ex()};",f"always_ff @({clk()}) begin if ({bit()}) {W1} <= {ex()}; if ({bit()}) {W1}[{r.randrange(W)}] <= {bit()}; end",f"always_ff @(posedge clk) begin if ({bit()}) {W1} <= {ex()}; {m}{'[0]' if D else ''}[{r.randrange(N)}] <= {m}{'[1]' if D else ''}[{r.randrange(N)}]; end",f"always_ff @(posedge clk) begin {W1} = {ex()}; if ({bit()}) {W1} = {m}{j()}{i()} + 1; end",f"always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin " + (f"foreach ({m}[i,j]) {m}[i][j] <= '0;" if D else f"foreach ({m}[i]) {m}[i] <= '1;") + f" end else if ({bit()}) {W1} <= {ex()};"][k])
        L.append(r.choice([f"assign {q} = {m}{j()}{i()};",f"always_ff @(posedge clk) {q} <= {m}{j()}{i()};"])); w.append(q); outs.append(q)
    def comb():
        q=nm("q"); t=nm("t"); L.append(f"logic {R} {q}, {t};"); L.append(f"always_comb begin {t} = {ex()}; {q} = {t}; "+" ".join(r.choice([f"if ({bit()}) {q}[{r.randrange(W)}] = {bit()};",f"case ({r.choice(w)}[1:0]) 2'd0: {q} = {ex()}; 2'd1: {t} = {q}; default: {q} = {q} ^ {ex()}; endcase",f"for (int i = 0; i < {W}; i++) if ({r.choice(w)}[i]) {q}[i] = {r.choice(w)}[{W-1}-i];",f"{q} += {t};",f"unique casez ({r.choice(w)}[2:0]) 3'b1??: {t} = {ex()}; 3'b01?: {q} = {ex()}; default: ; endcase"]) for _ in range(r.randint(1,3)))+" end"); w.append(q); outs.append(q)
    def gen():
        g=nm("g"); q=nm("q"); L.append(f"logic {R} {q}; for (genvar i = 0; i < {W}; i++) begin : {g} logic x; if (i % 2) always_ff @(posedge clk) x <= {r.choice(w)}[i]; else assign x = {r.choice(w)}[{W-1}-i] ^ {bit()}; assign {q}[i] = x & {bit()}; end"); w.append(q); outs.append(q)
    def task():
        k=nm("k"); q=nm("q"); L.append(f"logic {R} {q}, {q}_s; task {k}(input logic {R} x, input logic y); if (y) {q} <= x; {q}_s = x + {q}_s; endtask always_ff @(posedge clk) begin {q}_s = {q}; {k}({ex()}, {bit()}); if ({bit()}) {k}({q}_s, {bit()}); end"); w.append(q); outs.append(q)
    def asrt():
        q=nm("q"); L.append(f"logic {R} {q} = 0; "+r.choice([f"assert property (@(posedge clk) disable iff (!rst_n) {bit()} |-> {bit()}) else {q} <= {ex()};",f"always_ff @(posedge clk) assert ({bit()}) {q} <= {ex()}; else begin {q} <= {q} + 1; end",f"assert property (@(posedge clk) {bit()} |=> $past({bit()})) {q} <= {q} + 1; else {q} <= {ex()};",f"always_ff @(posedge clk) {q} <= $past({ex()}, {r.randint(1,3)});",f"always_ff @(posedge clk) if ($rose({bit()}) || $fell({bit()}) || $stable({r.choice(w)})) {q} <= {ex()};",f"cover property (@(posedge clk) {bit()} && $changed({r.choice(w)})) {q} <= {q} + 1;"])); w.append(q); outs.append(q)
    def sub():
        m=nm("sub_"+name); q=nm("q"); K=r.randrange(1,5); P.append(f"interface {m}_if #(int K=1); logic {R} a, y; logic v; modport s(input a, v, output y); endinterface module {m} #(parameter int K = 1, parameter type T = logic {R}) (input logic clk, {m}_if.s i); T r; localparam T C = T'(K*3); always_ff @(posedge clk) if (i.v) r <= i.a + C; assign i.y = K[0] ? r : ~r; endmodule")
        L.append(f"{m}_if #({K}) i{q}(); assign i{q}.a = {ex()}; assign i{q}.v = {bit()}; {m} #(.K({K})) u{q}(.clk({r.choice(['clk','clk','~clk'])}), .i(i{q})); wire {R} {q} = i{q}.y;"); w.append(q); outs.append(q)
    def latch():
        q=nm("q"); L.append(f"logic {R} {q}; always_latch if ({r.choice(['!clk','clk','!clk && '+bit(),bit()])}) {q} = {ex()};"); w.append(q); outs.append(q)
    def dclk():
        q=nm("q"); L.append(f"logic {q}_c = 0; always_ff @(posedge clk) {q}_c <= {r.choice(['~'+q+'_c',bit()])}; logic {R} {q}; always_ff @(posedge {q}_c or negedge rst_n) if (!rst_n) {q} <= 0; else {q} <= {ex()};"); w.append(q); outs.append(q)
    for f in r.choices([reg,struct,arr,comb,gen,task,asrt,sub,latch,dclk],weights=[4,2,4,4,2,2,3,2,2,2],k=r.randint(2,6)): f()
    return "\n".join(P)+f"\nmodule {name}(input logic clk, input logic rst_n, input logic en, sel, input logic {R} d, e, output logic [{W*len(outs)-1}:0] o);\n  "+"\n  ".join(L)+f"\n  assign o = {{{', '.join(outs)}}};\nendmodule\n","clk="+r.choice(["2","2","4"])
