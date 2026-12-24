"""two or three blocks one inside the other, an array of three elements written whole or in part, exits from each of them"""
import random
def make(n, r):
    seq=r.random()<.75; op="<=" if seq else "="
    C=lambda: r.choice("xyzw")+f"[{r.randrange(4)}]"; V=lambda: r.choice(["a","b","c","a^b","a^c","8'h0"])
    def W(): return f"t[{r.randrange(3)}] {op} {V()};" if r.random()<.85 else f"t[{r.randrange(3)}][{r.choice([0,4])}+:4] {op} {r.choice('abc')}[3:0];"
    def ws(m): return " ".join(W() for _ in range(r.randint(1,m)))
    cnt=[0]
    def part(names):
        k=r.random()
        ex=lambda: f"disable {r.choice(names)};"
        if k<.35: return f"if ({C()}) begin {ws(2)} end else begin {ws(2)} if ({C()}) {ex()} end"
        if k<.55: return f"if ({C()}) begin {ws(2)} {ex()} end"
        if k<.7: return f"case (x[1:0]) 2'd0: begin {ws(2)} end 2'd1: begin {ws(2)} {ex()} end 2'd2: begin {ws(1)} if ({C()}) {ex()} end default: ; endcase"
        if k<.85: return ws(2)
        return f"if ({C()}) begin {ws(1)} if ({C()}) begin {ws(1)} {ex()} end {ws(1)} end"
    def blk(d,names):
        cnt[0]+=1; me=f"B{cnt[0]}"; names=names+[me]; out=[]
        for _ in range(r.randint(1,2)): out.append(part(names))
        if d<2: out.append(blk(d+1,names))
        for _ in range(r.randint(0,2)): out.append(part(names))
        return f"begin : {me} {' '.join(out)} end"
    pre="" if seq else "t[0]=0; t[1]=a; t[2]=b; "
    return f"module {n}(input clk, input [3:0] x,y,z,w, input [7:0] a,b,c, output logic [7:0] t [0:2]);\n{'always_ff @(posedge clk)' if seq else 'always_comb'} begin {pre}{blk(0,[])} end\nendmodule\n"
