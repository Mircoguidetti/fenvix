"""rare features as small bodies, joined at random; each body: function(r, i, a, b, c, ck) -> (declarations at module level, output expression of 8 bits). a, b, c: 8-bit expressions"""
import random
def T(f): B.append(f); return f
B=[]
@T
def enum(r,i,a,b,c,ck):
    vals=r.sample(range(16),r.randint(3,6)); n=",".join(f"E{i}{k}=4'd{v}" for k,v in enumerate(vals))
    return f"typedef enum logic [3:0] {{{n}}} e{i}_t; e{i}_t s{i}; always_ff @({ck}) if ({c}[7]) s{i} <= E{i}0; else if ({a}[0]) s{i} <= s{i}.{r.choice(['next()','prev()','next(2)','prev(3)'])}; else if ({b}[1:0]==0) s{i} <= e{i}_t'({b}[5:2]);", f"{{s{i}.next, s{i}}}"
@T
def static(r,i,a,b,c,ck):
    return f"function static [7:0] fs{i}(input [7:0] x, input e); static logic [7:0] tot = 8'd{r.randrange(256)}; if (e) tot = tot {r.choice('+^-')} x; return tot; endfunction logic [7:0] q{i}; always_ff @({ck}) begin if ({b}[0]) q{i} <= fs{i}({a}, {c}[1]); {r.choice(['', f'else if ({c}[2]) q{i} <= fs{i}({b}, 1) ^ 8d1;'.replace('8d1',chr(56)+chr(39)+'d1')])} end", f"q{i}"
@T
def tri(r,i,a,b,c,ck):
    k=r.choice(["tri1","tri0","wire"]); x=f"{k} [7:0] z{i}; assign z{i} = {a}[7] ? {b} : 8'hzz; assign z{i} = !{a}[7] {'&& '+c+'[0] ' if k!='wire' else ''}? {c} : 8'hzz;"
    return x+f" logic [7:0] q{i}; always_ff @({ck}) q{i} <= z{i} + q{i};", f"(q{i} ^ z{i})"
@T
def asc(r,i,a,b,c,ck):
    lo=r.choice([-4,0,3]); return f"logic [{lo}:{lo+7}] v{i}; logic [0:7] m{i}[{lo+3}:{lo}]; always_ff @({ck}) begin v{i}[{lo} + 32'({a}[2:0]) {r.choice(['+:','-:']) if 0 else '+:'} 1] <= {b}[0]; m{i}[{lo} + 32'({a}[1:0])][{b}[2:0]] <= {c}[3]; if ({c}[7:6]==0) m{i}[{lo+1}] <= v{i}; end", f"(v{i} ^ m{i}[{lo} + 32'({c}[1:0])])"
@T
def uni(r,i,a,b,c,ck):
    return f"typedef union packed {{ logic [15:0] w; struct packed {{ logic [7:0] h, l; }} b; logic [3:0][3:0] n; }} u{i}_t; u{i}_t u{i}, w{i}; always_comb begin w{i} = u{i}; w{i}.n[{a}[1:0]] {r.choice(['+=','^=','-='])} {b}[3:0]; if ({c}[0]) w{i}.b.h = w{i}.b.l; end always_ff @({ck}) begin u{i} <= w{i}; if ({c}[1]) u{i}.b.l <= {a}; end", f"(w{i}.b.h ^ u{i}.b.l)"
@T
def latg(r,i,a,b,c,ck):
    return f"logic l{i}; always_latch if (!clk) l{i} = {a}[0] | {b}[7]; wire g{i} = clk & l{i}; logic [7:0] q{i}; always_ff @(posedge g{i}{r.choice(['', ' or posedge rst'])}) " + (f"q{i} <= q{i} + {c};" if r.random()<.5 else f"if (rst) q{i} <= 8'd{r.randrange(256)}; else q{i} <= {c};"), f"q{i}"
@T
def fdiv(r,i,a,b,c,ck):
    return f"logic d{i} = 0; logic [7:0] q{i}; always_ff @({ck}) d{i} <= {r.choice(['~d%d'%i, a+'[3]', 'd%d ^ %s[0]'%(i,b)])}; always_ff @({r.choice(['posedge','negedge'])} d{i}) q{i} <= q{i} ^ {c};", f"(q{i} + 8'(d{i}))"
@T
def iface(r,i,a,b,c,ck):
    return f"ifc bi{i}(clk); prd pi{i}(bi{i}, {a}[0], {b}); cns ci{i}(bi{i}, {c}[0]); ", f"(bi{i}.acc ^ {{4'd0, bi{i}.n}})"
@T
def rec(r,i,a,b,c,ck):
    return f"function automatic [7:0] fr{i}(input [7:0] x, input [2:0] n); if (n == 0) return x; return fr{i}({{x[6:0], x[7]}} ^ 8'(n), n - 1); endfunction logic [7:0] q{i}; always_ff @({ck}) q{i} <= fr{i}({a}, {b}[2:0]);", f"(q{i} ^ fr{i}({c}, 3'd{r.randint(1,5)}))"
@T
def smp(r,i,a,b,c,ck):
    return f"logic [7:0] q{i}, p{i}; always_ff @({ck}) begin p{i} <= {a}; if ($rose({b}[0]) || $fell(p{i}[1])) q{i} <= $past({c}{r.choice(['',', 2'])}); else if ($changed(p{i})) q{i} <= q{i} + 1; end", f"q{i}"
@T
def dyn(r,i,a,b,c,ck):
    return f"logic [31:0] w{i}; always_ff @({ck}) begin w{i}[8*{a}[1:0] +: 8] <= {b}; if ({c}[7]) w{i}[{c}[4:0] -: 1] <= {a}[7]; end", f"w{i}[4*{b}[1:0] +: 8]"
@T
def jump(r,i,a,b,c,ck):
    return f"logic [7:0] n{i}; logic f{i}; always_comb begin n{i} = 8'hff; f{i} = 0; for (int k=0;k<8;k++) begin if ({a}[k] & {b}[k]) continue; if ({c}[k]) begin n{i} = 8'(k); f{i} = 1; break; end end end logic [7:0] q{i}; always_ff @({ck}) if (f{i}) q{i} <= q{i} + n{i};", f"(q{i} ^ n{i})"
@T
def memr(r,i,a,b,c,ck):
    d=r.choice([4,6,8]); return f"logic [7:0] m{i}[{d}]; logic [7:0] q{i}; always_ff @({ck}) begin if ({a}[7]) m{i}[{b}[2:0]] <= {c}; {r.choice([f'if ({c}[0]) m{i}[{a}[2:0]][3:0] <= {b}[7:4];',''])} q{i} <= m{i}[{c}[2:0]]; end", f"(q{i} ^ m{i}[{a}[2:0]])"
@T
def blk(r,i,a,b,c,ck):
    return f"logic [7:0] x{i}, y{i}; always @({ck}) begin x{i} = {a} + y{i}; if (x{i}[0]) y{i} = x{i} ^ {b}; else x{i} = {c}; end", f"(x{i} - y{i})"
@T
def lvlist(r,i,a,b,c,ck):
    return f"logic [7:0] x{i}; wire [7:0] sa{i} = {a}, sb{i} = {b}; always @(sa{i} or sb{i}) x{i} = sa{i} ^ (sb{i} >> 1); logic [7:0] q{i}; always @(q{i}n or sb{i}) q{i} = q{i}n | sb{i}; wire [7:0] q{i}n = {c} & x{i};", f"(x{i} + q{i})"
@T
def arst(r,i,a,b,c,ck):
    return f"logic [7:0] q{i}; wire r{i} = {r.choice(['rst', a+'[0] & rst', 'rst | (&'+b+'[2:0])'])}; always_ff @(posedge clk or posedge r{i}) if (r{i}) q{i} <= {r.choice(['0', c, chr(39)+'1'])}; else q{i} <= q{i} + {b};", f"q{i}"
@T
def func(r,i,a,b,c,ck):
    return f"task automatic tk{i}(input [7:0] x, output [3:0] hi, inout [7:0] ac); logic [7:0] t; t = x * ac; hi = t[7:4]; if (t[0]) return; ac = ac + t; endtask logic [7:0] ac{i}; logic [7:0] o{i}; always @({ck}) begin tk{i}({a}, o{i}[{r.choice(['7:4','5:2'])}], ac{i}); if ({b}[0]) tk{i}({c}, o{i}[3:0], ac{i}); end", f"(o{i} ^ ac{i})"
@T
def sgn(r,i,a,b,c,ck):
    return f"logic signed [7:0] q{i}; logic signed [11:0] s{i}; always_ff @({ck}) q{i} <= ($signed({a}) >>> {b}[2:0]) + $signed({c}[3:0]); assign s{i} = q{i} * $signed({b}) / ($signed({c}) | 1);", f"s{i}[{r.choice(['7:0','11:4'])}]"
@T
def pop(r,i,a,b,c,ck):
    return f"logic [3:0] n{i}; assign n{i} = 4'($countones({a} ^ {b})); logic [7:0] q{i}; always_ff @({ck}) if ($onehot0({c}) || {a} inside {{[8'h20:8'h7f], 8'h03, [8'hf0:8'hf3]}}) q{i} <= {{<<{{{c}}}}}; else q{i}[n{i}[2:0]] <= n{i}[3];", f"(q{i} + n{i})"
@T
def hier(r,i,a,b,c,ck):
    return f"hsub #(.W({r.choice([4,8])})) h{i}(clk, {a}, {b}); always_ff @({ck}) if ({c}[0]) h{i}.loc <= {c}[7:1];", f"(h{i}.o ^ 8'(h{i}.loc))"
@T
def asrt(r,i,a,b,c,ck):
    return f"logic [7:0] f{i} = 0; as{i}: assert property (@(posedge clk) {a}[0] {r.choice(['|=>','|->'])} {b}[0] | {c}[1]) {r.choice(['else','f%d <= f%d + 3; else'%(i,i)])} f{i} <= f{i} ^ 8'd{r.randrange(1,256)};", f"f{i}"
@T
def udp(r,i,a,b,c,ck):
    return f"wire [7:0] y{i}; mxu um{i}[7:0](y{i}, {a}, {b}, {c}[{r.randrange(8)}]); logic [7:0] q{i}; always_ff @({ck}) q{i} <= y{i} - q{i};", f"(q{i} ^ y{i})"
@T
def pstr(r,i,a,b,c,ck):
    return f"typedef struct packed {{ logic v; logic [2:0] t; logic [3:0] d; }} e{i}_t; e{i}_t [3:0] q{i}; logic [1:0] h{i}; always_ff @({ck}) begin if ({a}[0]) begin q{i}[h{i}] <= '{{v:1'b1, t:{a}[3:1], d:{b}[3:0]}}; h{i} <= h{i} + 1; end foreach (q{i}[k]) if (q{i}[k].v && q{i}[k].t == {c}[2:0]) q{i}[k].v <= 0; end", f"(q{i}[{b}[5:4]] ^ 8'(h{i}))"
COMMON="""primitive mxu(o,a,b,s); output o; input a,b,s; table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; endtable endprimitive
interface ifc(input logic clk); logic [7:0] d, acc; logic v, r; logic [3:0] n; task send(input logic [7:0] x); d <= x; v <= 1; endtask function automatic logic fire(); return v & r; endfunction endinterface
module prd(ifc b, input go, input [7:0] x); always_ff @(posedge b.clk) if (go) b.send(x); else if (b.r) b.v <= 0; endmodule
module cns(ifc b, input st); assign b.r = ~st & (b.n != 4'hf); always_ff @(posedge b.clk) if (b.v & b.r) begin b.acc <= b.acc + b.d; b.n <= b.n + 1; end else if (st) b.n <= '0; endmodule
module hsub #(parameter W=8)(input clk, input [7:0] a, input [7:0] b); logic [W-1:0] loc; logic [7:0] o; always_ff @(posedge clk) o <= a + 8'(loc); endmodule
"""
def make(name,r):
    n=r.randint(3,5); sig=["a","b","c","a","b"]; body=[]; clks=["posedge clk"]*5+["negedge clk"]
    for i in range(n):
        f=r.choice(B); x=[r.choice(sig) for _ in range(3)]; ck=r.choice(clks)
        if i and r.random()<.15: ck=f"{r.choice(['posedge','negedge'])} o{i-1}x[{r.randrange(8)}]"
        if r.random()<.1: ck+=f" iff {r.choice(sig)}[{r.randrange(8)}]"
        d,o=f(r,i,*x,ck); body.append(d); body.append(f"wire [7:0] o{i}x = {o};"); sig+= [f"o{i}x"]*2
        if r.random()<.2: sig.append(f"o{i}x"); body.append("")
    tops=[f"o{i}x" for i in range(n)]
    r2=body[:]
    return f"//C clk=2 rst\n{COMMON}module {name}(input clk, input rst, input [7:0] a, input [7:0] b, input [7:0] c, output [{8*n-1}:0] y);\n"+"\n".join(r2)+f"\nassign y = {{{','.join(tops)}}};\nendmodule\n"
if __name__=="__main__":
    import sys; print(make("t",random.Random(int(sys.argv[1]))))
