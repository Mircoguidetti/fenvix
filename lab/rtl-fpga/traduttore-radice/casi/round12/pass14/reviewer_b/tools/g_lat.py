"""latches in chains and rings that logic closes only through registers: latches open high and low from clocks and gates of gates, processes that write a latch and a wire together, latches of vectors with an
enable for each lane, enables made from other latches, functions between them, gates used as clocks, resets, a memory of latches, in more than one module"""
def make(name,r):
    c=r.choice; L=[]; data=["d","e"]; bits=["en","te","d[0]","e[7]"]; ck=["clk","clk2"] if r.random()<.35 else ["clk"]; gates=list(ck); n=0; outs=[]
    lat={}   # name: phase clock expression it is open with
    def ex(d=0):
        k=r.random()
        if d>1 or k<.4: return c(data)
        if k<.6: return f"({ex(d+1)} {c('+^&|-')} {ex(d+1)})"
        if k<.7: return f"({bt()} ? {ex(d+1)} : {ex(d+1)})"
        if k<.8: x=c(data); return f"{{{x}[{c([3,4])}:0], {c(data)}[7:4]}}" 
        if k<.9: return f"fn({c(data)}, {c(data)})"
        return f"({c(data)} >> {c(data)}[1:0])"
    def bt():
        k=r.random()
        if k<.5: return c(bits)
        if k<.7: return f"({c(bits)} {c('&|^')} {c(bits)})"
        if k<.85: return f"({c(data)} {c(['==','<','!='])} {c(data)})"
        return f"(^{c(data)})"
    regs=[]
    for i in range(r.randint(1,3)): L.append(f"logic [7:0] q{i}; logic b{i};"); regs.append(i)
    data+= [f"q{i}" for i in regs]; bits+=[f"b{i}" for i in regs]
    for i in range(r.randint(3,7)):
        k=r.random(); g=c(gates); op=c([g,f"!{g}",f"!{g}",f"~{g}"])
        if k<.25: L.append(f"logic [7:0] l{i}; always_latch if ({op}) l{i} {c(['=','<='])} {ex()};"); data.append(f"l{i}")
        elif k<.4: L.append(f"logic l{i}; always_latch if ({op}) l{i} = {bt()}; wire g{i} = {op.lstrip('!~') if op[0] in '!~' else '~'+op} & l{i};"); gates.append(f"g{i}"); bits.append(f"l{i}")
        elif k<.52: L.append(f"logic [7:0] l{i}, w{i}; always @* begin w{i} = {ex()}; if ({op}) l{i} = w{i} {c('^+')} {c(data)}; end"); data+=[f"l{i}",f"w{i}"]
        elif k<.62: L.append(f"logic [7:0] l{i}; for (genvar k = 0; k < 2; k++) begin : a{i} wire [7:0] t = {ex()}; wire o = {op} & {bt()}; always_latch if (o) l{i}[4*k +: 4] = t[4*k +: 4]; end"); data.append(f"l{i}")
        elif k<.72: L.append(f"logic [7:0] l{i}, k{i}; always_latch begin if ({op}) begin if ({bt()}) l{i} = {ex()}; k{i} = {ex()}; end end"); data+=[f"l{i}",f"k{i}"]
        elif k<.8: L.append(f"wire [7:0] l{i}; wire y{i}; {name}_l u{i}({g}, {bt()}, {ex()}, l{i}, y{i});"); data.append(f"l{i}"); gates.append(f"y{i}")
        elif k<.87: L.append(f"logic [7:0] m{i}[4]; always_latch if ({op} & {bt()}) m{i}[{c(['q0','d'])}[1:0]] = {ex()}; wire [7:0] l{i} = m{i}[{c(data)}[3:2]];"); data.append(f"l{i}")
        else: L.append(f"wire [7:0] l{i} = {ex()};"); data.append(f"l{i}")
        outs.append(f"l{i}")
    for i in regs:
        g=c(gates); ed=c(["posedge","posedge","negedge"]); rs=r.random()<.3
        if r.random()<.5: L.append(f"always_ff @({ed} {g}{' or negedge rst_n' if rs else ''}) {'if (!rst_n) begin q%d <= 3; b%d <= 0; end else '%(i,i) if rs else ''}begin q{i} <= {ex()}; b{i} <= {bt()}; end")
        else: L.append(f"always_ff @({ed} {g}) if ({bt()}) q{i} <= {ex()}; always_ff @({c(['posedge','negedge'])} {c(gates)}) b{i} <= {bt()};")
    outs+= [f"q{i}" for i in regs]+[f"b{i}" for i in regs]
    r2=L[len(regs):]; 
    return (f"//C clk=2{',clk2=6@1' if len(ck)>1 else ''} {'rst_n'}\nmodule {name}_l(input c, e, input [7:0] d, output reg [7:0] q, output g); reg h; always @(*) if (~c) h = e; assign g = c & h; always @(*) if (g) q = d; endmodule\nmodule {name}(input clk, clk2, rst_n, en, te, input [7:0] d, e, output [{len(outs)-1}:0][7:0] o);\n"
      "function automatic [7:0] fn(input [7:0] x, y); fn = x; if (y[0]) fn = {x[0], x[7:1]} ^ y; endfunction\n"+"\n".join(" "+x for x in L[:len(regs)]+order(r2))+"\n"+"\n".join(f" assign o[{i}] = 8'({x});" for i,x in enumerate(outs))+"\nendmodule\n")
def order(x): return x
