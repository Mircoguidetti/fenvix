"""processes whose list has signals that never change, made in many ways, in many places, with copies"""
import re
def made(r):
    
    con=r.choice(["a & !a","a & ~a","a ^ a","(d & 4'd0) != 0","P & a","d < 4'd0","d > 4'd15","a ? P : P","a | !a","a | ~P","(d ^ d) == 0","Z & a","&{a, 1'b0}","f0(a)","q0 & a","!(d == d)","(d >> 4) != 0","d[0] & (d == 6)","W3[a]", "u0.z & a"])
    con2=r.choice([con,"a & !a","b & P","b","q0","1'b0","d == d"])
    how=r.randrange(5); cw=[f"wire w = {con};",f"logic w; assign w = {con};",f"logic w; always_comb w = {con};",f"wire [1:0] ww; assign ww = {{b, {con}}}; wire w = ww[0];",f"reg w; always @* begin w = 0; if ({con}) w = 1; end"][how]
    lst=r.choice(["w","w","w or w2","w, w2","w or posedge clk","posedge w","edge w","w iff b","w or b","negedge w","w or posedge w2","posedge w or negedge w2"])
    act=r.choice(["y = d;","y = y + 1;","y = 4'd5;","n = n + 1; y = n;","if (b) y = d; else y = 3;","y = {d[0], y[3:1]};","m[d[1:0]] = d; y = m[0];","y = g; g = d;","for (int i = 0; i < 4; i++) y[i] = d[3-i];","$display(\"\"); y = ~d;" ,"y = y ^ d;","y[1:0] = d[1:0];"])
    ini=r.choice(["","","initial y = 4'd9;","initial begin y = 1; n = 2; g = 3; end"]); asg="="
    if r.random()<.25 and ("edge" in lst): act=act.replace("y = ","y <= ").replace("g = d","g <= d").replace("n = n + 1; y <= n","n <= n + 1; y <= n")
    if "iff" in lst or "edge" in lst: pass
    body=f"wire Z = 0; reg q0 = 0; always @(posedge clk) q0 <= q0 & a; localparam logic [1:0] W3 = 2'b00; function automatic logic f0(input x); return x & 1'b0; endfunction sub u0(b); reg [3:0] g, n; reg [3:0] m [4]; {cw} wire w2 = {con2}; {ini} always @({lst}) begin {act} end always @(posedge clk) begin r <= r + y; end assign s = y ^ {{w, w2, 2'b0}};"
    p="module sub(input x); wire z = x & !x; endmodule "
    P="input clk, a, b, input [3:0] d, output reg [3:0] y, r, output [3:0] s"
    v0,v1=r.choice([(0,1),(1,0),(0,0),(1,1)]); pl=r.randrange(4)
    if pl==0: return p+f"module t({P}); localparam P = 1'b{v0}; {body} endmodule"
    if pl==1: return p+f"module c #(parameter P = 1'b0)({P}); {body} endmodule module t({P}, output [3:0] y2, r2, s2); c #(1'b{v0}) i(.*); c #(1'b{v1}) j(clk, b, a, ~d, y2, r2, s2); endmodule"
    if pl==2: return p+f"module c(input P, {P}); {body} endmodule module t({P}, output [3:0] y2, r2, s2); c i(1'b{v0}, clk, a, b, d, y, r, s); c j(1'b{v1}, clk, 1'b0, a, d, y2, r2, s2); endmodule"
    return p+f"module t({P}); for (genvar k = 0; k < 2; k++) begin : G localparam P = k[0]; logic [3:0] y, r, s; {body} end assign y = G[0].y, r = G[0].r ^ G[1].r, s = G[1].s; endmodule"


def make(name, r): return re.sub(r"\bmodule t\b", f"module {name}", made(r)) + "\n"
