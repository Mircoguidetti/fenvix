"""small hierarchies: the same few cells (register, latch, gate, counter with initial, comb with always @*, task cell), wired at random with constants, bits of vectors, their own outputs, clocks made inside; initial values against logic; always_comb that writes several things"""
CELLS="""
module c_ff #(parameter W=4, I=0, B=0)(input ck, input [W-1:0] d, output reg [W-1:0] q); if (I) initial q = I; if (B) always @(posedge ck) q = d; else always @(posedge ck) q <= d; endmodule
module c_ffr #(parameter W=4, P=0, V=0)(input ck, rn, input [W-1:0] d, output reg [W-1:0] q); always @(posedge ck or negedge rn) if (!rn) q <= V; else if (P) q <= d; else q <= q + d; endmodule
module c_lat #(parameter W=4)(input g, input [W-1:0] d, output reg [W-1:0] q); always_latch if (g) q = d; endmodule
module c_icg(input ck, en, output g); reg l; always @(ck or en) if (!ck) l <= en; assign g = ck & l; endmodule
module c_div #(parameter K=1, B=0)(input ck, output reg o); reg [2:0] c; initial begin c = 0; o = 0; end if (B) always @(posedge ck) begin if (c == K) begin c = 0; o = ~o; end else c = c + 1; end else always @(posedge ck) if (c == K) begin c <= 0; o <= ~o; end else c <= c + 1; endmodule
module c_mix #(parameter W=4, M=0)(input [W-1:0] a, b, input s, output reg [W-1:0] y, output reg z); if (M==1) initial begin y = 1; z = 1; end always @* begin z = 0; case (M) 0: y = s ? a : b; 1: begin y = a; if (s) {z, y} = a + b; end 2: begin y = b; for (int i = 0; i < W; i++) if (a[i] & s) y[i] = ~y[i]; z = ^y; end default: begin y = '0; if (a > b) begin y = a - b; z = s; end end endcase end endmodule
module c_mem #(parameter W=4, B=0)(input ck, we, input [1:0] wa, ra, input [W-1:0] d, output [W-1:0] q); reg [W-1:0] m [0:3]; if (B) initial for (int i=0;i<4;i++) m[i] = i; always @(posedge ck) if (we) m[wa] <= d; assign q = m[ra]; endmodule
module c_sync(input ck, rn, d, output q); reg [1:0] s; always @(posedge ck, negedge rn) if (!rn) s <= 0; else s <= {s[0], d}; assign q = s[1]; endmodule
"""
def make(name, r):
    W=4; n=r.randint(4,9); two=r.random()<.4
    t="//C clk=2"+(",ck2="+r.choice(["2","4","6@1","4@1","10@3"]) if two else "")+"\n"+CELLS.replace("module c_",f"module {name}_c_")
    p=[f"input clk"]+(["input ck2"] if two else [])+["input rn","input [3:0] a, b","input s, e"]
    vecs=["a","b"]; bits=["s","e"]; clks=["clk"]+(["ck2"] if two else []); body=[]; outs=[]
    # forward names allowed only from state cells
    kinds=[r.choice(["ff","ff","ff","ffr","lat","icg","div","mix","mix","mix","mem","sync","wire"]) for _ in range(n)]
    st=[k for k,x in enumerate(kinds) if x in("ff","ffr","mem")]
    for k in st: body.append(f"wire [3:0] v{k};"); 
    def v(own=True):
        c=r.random()
        if c<.1: return f"4'd{r.randrange(16)}"
        if c<.25: return f"{{{b()}, {v()}[2:0]}}" if False else f"{{{b()}, {b()}, 2'd{r.randrange(4)}}}"
        return r.choice(vecs+[f"v{k}" for k in st])
    def b():
        c=r.random()
        if c<.1: return r.choice(["1'b0","1'b1"])
        if c<.4: return f"{r.choice(vecs)}[{r.randrange(4)}]"
        if c<.5: return f"({r.choice(vecs)} == 4'd{r.randrange(16)})"
        return r.choice(bits)
    def ck():
        c=r.random()
        return ("~" if c<.12 else "")+r.choice(clks+clks[-1:])
    def rn(): return r.choice(["rn","rn","rn",f"(rn & {r.choice(bits)})","1'b1"]) 
    N=name+"_c_"
    for k,x in enumerate(kinds):
        if x=="ff": body.append(f"{N}ff #(4,{r.choice([0,0,5])},{int(r.random()<.25)}) u{k}({ck()}, {v()}, v{k});"); vecs.append(f"v{k}")
        elif x=="ffr": body.append(f"{N}ffr #(4,{r.randrange(2)},{r.randrange(16)}) u{k}({ck()}, {rn()}, {v()}, v{k});"); vecs.append(f"v{k}")
        elif x=="lat": body.append(f"wire [3:0] v{k}; {N}lat u{k}({r.choice([b(),ck()])}, {v()}, v{k});"); vecs.append(f"v{k}")
        elif x=="icg": body.append(f"wire g{k}; {N}icg u{k}({ck()}, {b()}, g{k});"); clks.append(f"g{k}")
        elif x=="div": body.append(f"wire g{k}; {N}div #({r.randrange(3)},{int(r.random()<.4)}) u{k}({ck()}, g{k});"); clks.append(f"g{k}"); bits.append(f"g{k}")
        elif x=="mix": body.append(f"wire [3:0] v{k}; wire b{k}; {N}mix #(4,{r.randrange(4)}) u{k}({v()}, {v()}, {b()}, v{k}, b{k});"); vecs.append(f"v{k}"); bits.append(f"b{k}")
        elif x=="mem": body.append(f"{N}mem #(4,{r.randrange(2)}) u{k}({ck()}, {b()}, {r.choice(vecs)}[1:0], {r.choice(vecs)}[3:2], {v()}, v{k});"); vecs.append(f"v{k}")
        elif x=="sync": body.append(f"wire b{k}; {N}sync u{k}({ck()}, {rn()}, {b()}, b{k});"); bits.append(f"b{k}")
        else: body.append(f"wire [3:0] v{k}; assign v{k} = {v()} {r.choice('^+&|-')} {v()};"); vecs.append(f"v{k}")
    outs=[f"output [3:0] o_{x}" for x in vecs[2:]]+[f"output o_{x}" for x in bits[2:]]
    return t+f"module {name}({', '.join(p+outs)});\n "+"\n ".join(body)+"\n "+" ".join(f"assign o_{x} = {x};" for x in vecs[2:]+bits[2:])+"\nendmodule\n"
