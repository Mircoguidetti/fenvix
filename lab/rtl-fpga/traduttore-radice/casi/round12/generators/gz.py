"""random circuits: processes that share vectors, arrays and structs in pieces, with = or <=, at positions with a fixed part and a moving part, functions with loops, calls in array literals, instances on slices"""
import random
def text(name, seed):
    r=random.Random(seed); c=r.choice; o=[]
    W=c([8,8,16,12]); N=c([2,4,3])
    clk=lambda: c(["posedge clk"]*5+["posedge clk or posedge rst","posedge clk or negedge rn","negedge clk"])
    o.append(f"module {name}(input clk, input rst, input rn, input [7:0] a, input [7:0] b, input [2:0] i, input [2:0] j, input e, output [{W-1}:0] ov, output [{W-1}:0] ow, output [{8*N-1}:0] om, output [7:0] oq, output [7:0] oz);")
    o.append("typedef struct packed { logic [2:0] h; logic v; logic [3:0] l; } st;")
    o.append(f"logic [{W-1}:0] v; logic [{W-1}:0] w; logic [7:0] m[{N}]; logic [7:0] q; st z; logic [7:0] u[2]; st s; logic [7:0] t;")
    fn=[]
    for k in range(3):
        body=c([ "f{k} = x ^ {c};","begin f{k} = 0; for (int n=0;n<8;n++) if (x[n]) f{k} = f{k} + n; end",
          "if (x[{b}]) f{k} = x + 1; else f{k} = {{x[3:0],x[7:4]}};","begin logic [7:0] y; y = x; if (y[{b}]) y = y >> 1; f{k} = y ^ {c}; end",
          "case (x[1:0]) 0: f{k} = 3; 1: f{k} = x; default: f{k} = ~x; endcase","begin for (int n=0;n<8;n++) f{k}[n] = x[7-n]; end",
          "begin if (x[{b}]) return x; f{k} = 8'd{c}; end"]).format(k=k,b=r.randrange(8),c=r.randrange(256))
        o.append(f"function automatic [7:0] f{k}(input [7:0] x); {body} endfunction")
    def leaf(rd):
        return c(["a","b","a","b","{5'd0,i}","{j,i,2'd1}",f"8'd{r.randrange(256)}"]+rd)
    def ex(rd,d=2):
        if d==0 or r.random()<.25: return leaf(rd)
        k=r.randrange(9); x=lambda:ex(rd,d-1)
        return [lambda:f"({x()} ^ {x()})",lambda:f"({x()} + {x()})",lambda:f"({x()} & {x()})",lambda:f"({cond(rd)} ? {x()} : {x()})",lambda:f"f{r.randrange(3)}({x()})",lambda:f"({x()} - {x()})",lambda:f"({x()} | {x()})",lambda:f"({x()} >> i)",lambda:f"({x()} << 1)"][k]()
    def cond(rd): return c(["e","a[0]","b[i]","(a[3:0] > b[3:0])","(i == 3'd%d)"%r.randrange(8),f"({leaf(rd)} != 0)",f"^{leaf(rd)}"])
    parts=[]  # (lhs maker)
    rV=["v[7:0]","v[3:0]",f"{{4'd0,v[{W-1}:{W-4}]}}","{7'd0,v[i]}"]; rW=["w[7:0]","{7'd0,w[j]}",f"{{4'd0,w[{W-1}:{W-4}]}}"]; rM=["m[0]","m[1]",f"m[i % {N}]"]; rZ=["z","{5'd0,z.h}","{4'd0,z.l}"]; rq=["q"]
    # split v in pieces, given to processes
    H=W//2
    vp=c([[ [f"v[{H-1}:0]"],[f"v[{W-1}:{H}]"] ], [ ["v[{1'b0,i[1:0]}]","v[1:0]"],["v[{1'b1,i[1:0]}]"]+([f"v[{W-1}:8]"] if W>8 else []) ], [[f"v[{k}]"] for k in range(4)]+[[f"v[{W-1}:4]"]], [["v"]], [[f"v[{H-1}:0]",f"v[{W-1}:{H}]","v[i]"]] ])
    ap=c([[["m[0]"],[f"m[{k}]" for k in range(1,N)]], [[f"m[i % {N}]","m[0]"]], [[f"m[i % {N}][3:0]"],[f"m[j % {N}][7:4]"]], [["m[{1'b0,i[0]}]"],["m[{1'b1,j[0]}]"]] if N==4 else [["m[0]"],["m[1]"]], [["m[0][j]","m[1]"]]])
    zp=c([[["z.h"],["z.v","z.l"]],[["z"]],[["z.h","z.v","z.l"]],[["z.l[1:0]","z.v"],["z.l[3:2]","z.h"]]])
    procs=[]
    kinds={}
    for nm,ps in (("v",vp),("m",ap),("z",zp),("q",[["q"]])):
        k=c(["ff","ff","ffb","comb","comb"]) if nm!="q" else "ff"
        kinds[nm]=k
        for p in ps: procs.append([nm,k,p])
    reads={"v":rV,"m":rM,"z":rZ,"q":rq}
    order=["v","m","z"]; r.shuffle(order)
    def allowed(nm,k):
        rd=["q"]*2
        if k!="comb": rd=[x for n in reads for x in reads[n]]+rW+["t","u[0]"]
        else:
            for n in order[:order.index(nm)]: rd+=reads[n]
            for n in reads:
                if kinds.get(n)!="comb": rd+=reads[n]
        return rd
    # merge some ff processes
    r.shuffle(procs); out=[]
    while procs:
        g=[procs.pop()]
        while procs and r.random()<.35 and procs[-1][1]!="comb" and g[0][1]!="comb": g.append(procs.pop())
        out.append(g)
    def stm(targets,rd,op,comb,d=2):
        x=r.random(); t=c(targets)
        if d and x<.3: return f"if ({cond(rd)}) begin {stm(targets,rd,op,comb,d-1)} end"+(f" else begin {stm(targets,rd,op,comb,d-1)} end" if r.random()<.6 else "")
        if d and x<.38: return f"case (i[1:0]) 0: {stm(targets,rd,op,comb,0)} 1: {stm(targets,rd,op,comb,0)} default: {stm(targets,rd,op,comb,0)} endcase"
        if d and x<.45: return f"for (int n = 0; n < {c([2,3,'j'])}; n++) begin {stm(targets,rd+['n[7:0]'],op,comb,0)} end"
        if x<.5 and t=="m[0]" and False: pass
        return f"{t} {op} {ex(rd)};"
    for g in out:
        nm,k,_=g[0]
        if k=="comb":
            rd=allowed(nm,k); t=g[0][2]; init=" ".join(f"{x} = {ex(rd,1)};" for x in t) if r.random()<.85 else ""
            if len(t)>1 or not init or r.random()<.7:
                kw="always_comb" if init else "always @*"; tail=""
                o.append(f"{kw} begin {init} {stm(t,rd,'=',True)} {stm(t,rd,'=',True) if r.random()<.4 else ''} end")
            else: o.append(f"assign {t[0]} = {ex(rd)};") if t[0] and "i" not in t[0] else o.append(f"always_comb begin {init} end")
        else:
            ck=clk(); body=""
            tmp=r.random()<.3; pre=""
            if tmp: pre=f"automatic logic [7:0] tt = {ex(allowed(nm,k),1)};"
            for nm,k,t in g:
                rd=allowed(nm,k)+(["tt"]*3 if tmp else [])
                body+=" ".join(stm(t,rd,"<=" if k=="ff" else "=",False) for _ in range(r.randint(1,2)))+" "
            if "rst" in ck or "rn" in ck:
                rs="rst" if "rst" in ck else "!rn"
                res=" ".join(f"{x} {'<=' if k=='ff' else '='} {c(['0','1'])};" for nm,k,t in g for x in t if "i" not in x and "j" not in x)
                body=f"if ({rs}) begin {res} end else begin {body} end"
            if tmp: body=f"begin {pre} {body} end"
            o.append(f"always @({ck}) begin {body} end")
    rd=[x for n in reads for x in reads[n]]
    o.append(c([f"assign u = '{{{leaf(rd)}, {leaf(rd)} + {leaf(rd)}}};", f"always_ff @(posedge clk) u <= '{{{leaf(rd)}, u[0]}};", f"always_comb begin u[0] = {ex(rd,1)}; u[1] = u[0] ^ {leaf(rd)}; end"]))
    o.append(c([f"assign t = f2(u[1]);",f"always_latch if (e) t = u[0];",f"always_latch if (clk) t = {ex(rd,1)};", f"assign t = {ex(rd,2)};"]))
    o.append(f"sub_{name} #({H}) s0(clk, {ex(rd,1)}, w[{H-1}:0]); sub_{name} #({W-H}) s1(clk, w[7:0] ^ t, w[{W-1}:{H}]);" if r.random()<.6 else f"assign w = {{v[{H-1}:0],v[{W-1}:{H}]}} ^ t;")
    o.append(f"assign ov = v; assign ow = w; assign oq = q ^ t; assign oz = z ^ u[a[0]]; assign om = {{{','.join(f'm[{k}]' for k in range(N))}}};")
    o.append("endmodule")
    o.append(f"module sub_{name} #(parameter P=4)(input clk, input [7:0] d, output logic [P-1:0] q); "+c(["always_ff @(posedge clk) q <= d ^ q;","always_ff @(posedge clk) for (int n=0;n<P;n++) q[n] <= n==0 ? d[0] : q[n-1];","always_ff @(posedge clk) begin q = d; q[0] = ^d; end","always_comb begin q = 0; if (d[0]) q = d[7:1]; end"])+" endmodule")
    return "\n".join(o)+"\n"


def make(name, r): return text(name, r.getrandbits(32))
