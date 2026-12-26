def gen(name,r):
    W=r.choice([8,8,16,32,40,64,70,100]); sg=r.choice(["","signed "])
    def body(x,p,q,depth):
        """an expression with odd values"""
        k=r.randrange(9); w=r.choice([1,2,4,8])
        if k==0: return f"{x}[{p} +: {w}]"
        if k==1: return f"{x}[{p} -: {w}]"
        if k==2: return f"{x} / {q}"
        if k==3: return f"{x} % {q}"
        if k==4: return f"{x}[{p}]"
        if k==5: return f"({x} >> {p}) ^ {q}"
        if k==6: return f"$signed({x}) / $signed({q})"
        if k==7: return f"{q} ** $signed({p})"
        return f"m[{p}] + {q}"
    fns=[]
    def fn(n,callee=None):
        loop=r.random()<.35; st="automatic " if r.random()<.8 else ""
        e=body("x","p","q",0); s=f"function {st}logic [{W-1}:0] {n}(input {sg}[{W-1}:0] x, input [6:0] p, input {sg}[7:0] q);"
        s+=" int z; begin " if not st else " begin "
        if loop: s+=f"{n} = 0; for (int j = 0; j < {r.choice([2,3,4])}; j++) {n} = {n} ^ ({body('x','(p + j)','q',0)});"
        else: s+=f"{n} = {e};"
        if callee and r.random()<.7: s+=f" {n} = {n} + {callee}({r.choice(['x','x + 1'])}, {r.choice(['p','p + 1','q','7'+chr(39)+'d'+str(r.randrange(100))])}, {r.choice(['q','p','0','8'+chr(39)+'hff','q - 1'])});"
        if r.random()<.3: s+=f" if (q == {r.randrange(4)}) {n} = {body('x','p','q',0)};"
        return s+" end endfunction"
    fns=[fn("g"),fn("f","g")]
    def tie(n,w):
        k=r.randrange(6); v=r.choice([0,0,1,255,3,5,W-1,W,W+3,W-2,127,128])%(1<<w)
        return [f"wire [{w-1}:0] {n} = {w}'d{v};",f"logic [{w-1}:0] {n}; always_comb {n} = {w}'d{v};",f"wire [{w-1}:0] {n} = T{n};",f"wire [{w-1}:0] {n} = d[{w-1}:0];",f"wire [{w-1}:0] {n} = T{n} + {w}'(c & ~c);",f"logic [{w-1}:0] {n} = {w}'d{v};"][k]
    ps=[r.choice([0,1,W-1,W,W+2,W-3,100])%128 for _ in range(4)]; qs=[r.choice([0,0,1,255,3]) for _ in range(4)]
    call=lambda: f"{r.choice('fg')}({r.choice(['a','r','a ^ r'])}, {r.choice(['P','P','Tp','p','7'+chr(39)+'d'+str(ps[0])])}, {r.choice(['Q','Q','Tq','q'])})"
    sub=f"module sub{name} #(parameter [6:0] TP = 1, parameter [7:0] TQ = 1)(input clk, input c, input [{W-1}:0] a, input [15:0] d, input [6:0] p, input [7:0] q, output logic [{W-1}:0] r, output [{W-1}:0] y);\n localparam Tp = TP; localparam Tq = TQ; logic [7:0] m [{r.choice([4,8,16,5])}]; always_ff @(posedge clk) m[d[1:0]] <= d[7:0];\n "+"\n ".join(fns)+"\n "+tie("P",7).replace("TP","TP")+" "+tie("Q",8)+f"\n assign y = {call()} ^ {call()};\n "+r.choice([f"always_ff @(posedge clk) r <= {call()};",f"always_ff @(posedge clk) if (c) r <= {call()}; else r <= {call()};",f"always_ff @(posedge clk) case (d[1:0]) 0: r <= {call()}; 1: r <= {call()}; default: r <= a; endcase"])+"\nendmodule\n"
    n=r.choice([1,2,3]); t=sub+f"module {name}(input clk, input c, input [{W-1}:0] a, input [15:0] d, "+", ".join(f"output [{W-1}:0] r{k}, y{k}" for k in range(n))+");\n"
    for k in range(n):
        t+=f" sub{name} #(.TP({ps[k]}), .TQ({qs[k]})) u{k}(.clk, .c, .a(a{' ^ d' if k else ''}), .d, .p({r.choice(['7'+chr(39)+'d'+str(ps[k]),'d[6:0]','d[2:0]'])}), .q({r.choice(['8'+chr(39)+'d'+str(qs[k]),'d[15:8]','8'+chr(39)+'d0'])}), .r(r{k}), .y(y{k}));\n"
    return t+"endmodule\n"
def make(name,r): return "//C " + "clk=2" + "\n" + gen(name,r)
