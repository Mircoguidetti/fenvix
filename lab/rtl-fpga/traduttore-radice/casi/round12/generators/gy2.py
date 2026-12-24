"""random: several clocks made inside, latches, pieces of vectors written with = and <= by different processes, loops kept as loops, hierarchies"""
import random
def text(name, seed):
    r=random.Random(seed); c=r.choice; o=[]
    two=r.random()<.3
    o.append(f"module {name}(input clk, {'input clk2, ' if two else ''}input rst, input [7:0] a, input [7:0] b, input [2:0] i, input e, output [7:0] o0, output [7:0] o1, output [7:0] o2, output logic [7:0] o3, output [7:0] o4);")
    o.append("logic [7:0] v, w, x; logic [7:0] m[4]; logic d, g, l; logic [7:0] y; wire gk;")
    cks=["posedge clk"]*3+["negedge clk"]+(["posedge clk2"]*2 if two else [])
    mode=r.randrange(4)
    if mode==0: o.append("always @(posedge clk) d <= ~d; assign gk = d;")
    elif mode==1: o.append("always_latch if (!clk) l <= e; assign gk = clk & l; always @(posedge clk) d <= a[0];")
    elif mode==2: o.append("always @(posedge clk) d = ~d & e; assign gk = d;")
    else: o.append("always @(posedge clk) d <= a[1]; assign gk = v[0];")
    cks+= ["posedge gk"]*2+["posedge clk or posedge rst"]
    leaf=["a","b","{5'd0,i}","v","w","x","m[0]","m[i[1:0]]","{4'd0,v[7:4]}","{4'd3,w[3:0]}","{7'd0,d}","{7'd0,v[i]}","y"]
    def ex(rd,d=2):
        if d==0 or r.random()<.3: return c(rd)
        f=c(["({0} + {1})","({0} ^ {1})","({0} & {1})","(e ? {0} : {1})","({0} | {1})","({0} >> i[1:0])","(a[2] ? {1} : {0})"]); return f.format(ex(rd,d-1),ex(rd,d-1))
    def cond(): return c(["e","a[0]","b[7]","i[0]","(a < b)","v[1]","w[7]","(i == 3)"])
    def body(ts,op,rd):
        out=""
        for _ in range(r.randint(1,3)):
            t=c(ts); k=r.random(); s=f"{t} {op} {ex(rd)};"
            if k<.25: s=f"if ({cond()}) {s}"
            elif k<.4: s=f"if ({cond()}) {s} else {c(ts)} {op} {ex(rd,1)};"
            elif k<.55: s=f"for (int n = 0, q = i; n < {c([2,3,4])}; n++) begin if (n == 0 || {cond()}) {s} q = q + 1; end"
            elif k<.62: s=f"for (int n = i; n < 7; n++) begin {s} end"
            out+=s+" "
        return out
    split={"v":c([[["v[3:0]","v[{1'b0,i[1:0]}]"],["v[7:4]","v[{1'b1,i[1:0]}]"]],[["v"]],[["v[0]"],["v[7:1]","v[4 +: 2]"]],[["v[1:0]"],["v[4:2]"],["v[7:5]"]]]),
           "w":c([[["w[3:0]"],["w[7:4]"]],[["w","w[i]"]],[["w[6:0]","w[2]"],["w[7]"]]]),
           "m":c([[["m[0]"],["m[1]","m[{1'b1,i[0]}]"]],[["m[i[1:0]]"]],[["m[i[1:0]][3:0]"],["m[i[1:0]][7:4]"]],[["m[0]","m[1]","m[2]"],["m[3]"]]])}
    for nm in "vwm":
        op=c(["<=","<=","="]); one=c(cks)
        for ts in split[nm]:
            ck=one if r.random()<.7 else c(cks); rd=leaf if op=="<=" else c([["a","b","{5'd0,i}"],["a","b","y"],leaf])
            extra=""
            if r.random()<.25 and "gk" not in ck: extra=f" o3 <= {ex(leaf,1)};" if not any("o3 <=" in z for z in o) else ""
            b=body(ts,op,rd)
            if "rst" in ck:
                res=" ".join(f"{t} {op} 0;" for t in ts if "i[" not in t and "i]" not in t); b=f"if (rst) begin {res} end else begin {b} end"
            o.append(f"always @({ck}) begin {b}{extra} end")
    if not any("o3 <=" in z for z in o): o.append("always_comb o3 = v ^ m[1];")
    rd=["a","v","w","m[2]","m[i[1:0]]","b"]
    o.append(c([f"assign x = {ex(rd)};",f"always_latch if ({c(['e','clk','d','a[0]'])}) x = {ex(rd,1)};",f"always_comb begin x = {ex(rd,1)}; for (int n=0;n<8;n++) if (a[n]) begin x[n] = ~x[n]; if (b[n]) break; end end",f"always_comb begin x[3:0] = v[3:0]; x[7:4] = 0; if (e) x[i] = w[i]; end"]))
    o.append(c([f"assign y = x + {ex(rd,1)};",f"always_comb begin y = x; if ({c(['e','a[1]'])}) y = {ex(rd+['x'],1)}; y[2:0] = y[4:2]; end",f"always_latch if (!clk) y = x;"]))
    o.append("assign o0 = v; assign o1 = w ^ y; assign o2 = m[i[1:0]]; assign o4 = m[0] ^ m[1] ^ m[2] ^ m[3] ^ x;")
    o.append("endmodule"); return "\n".join(o)+"\n"


def make(name, r): return text(name, r.getrandbits(32))
