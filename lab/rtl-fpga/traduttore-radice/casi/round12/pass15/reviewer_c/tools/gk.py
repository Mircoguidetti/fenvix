"""a variable with an `initial`, and logic whose value is always the same without being written as a number"""
import random, sys
def zero(r, d=0):
    x=r.choice(("en","f","a[0]","a[1]")); z="1'b0" if d>1 else r.choice(("1'b0", None)) or f"({zero(r,d+1)})"
    return r.choice((f"{x} & ~{x}", f"{x} ? {z} : {x}", f"!{x} ? {x} : {z}", f"{x} ^ {x}", f"{x} && !{x}", f"({x} | f) & ~({x} | f)", f"({x} & f) & ({x} & ~f)", f"{{1'b0,{x}}} > 2'd1", f"({x} == 1) & ({x} == 0)", f"{x} ? {z} : {z}", f"~({x} | ~{x})"))
def make(r):
    e=zero(r); inv=r.random()<.3; init=0 if inv else 1
    x=r.choice(("en","f","a[2]")); n="~" if inv else ""
    body=r.choice((f"v = {n}({e});", f"if ({x}) v = {int(inv)}; else v = {n}({e});", f"begin v = {int(inv)}; if ({x}) v = {n}({e}); end", f"if ({x}) v = {n}{x if r.random()<.0 else '('+zero(r)+')'}; else v = {n}({e});"))
    return f"module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);\nlogic v; initial v = {init}; always @* {body}\nalways_ff @(posedge clk) o <= {{8{{v}}}}; assign o2 = v;\nendmodule\n"
for s in range(int(sys.argv[1]),int(sys.argv[1])+int(sys.argv[2])): open(f"{sys.argv[3]}/k{s}.sv","w").write(make(random.Random(s)))
