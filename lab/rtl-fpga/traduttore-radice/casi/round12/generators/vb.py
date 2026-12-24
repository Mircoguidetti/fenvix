"""reader A, seventh pass: values that the C++ of Verilator keeps in an `int` (elements of arrays of 16 bits or fewer, comparisons, conditions), worked out on 32 bits and then taken to wider ones, compared, shifted, divided, used as positions"""
def make(name, r):
    n=[0]; D=[]; B=[]; outs=[]
    leaf=lambda: r.choice([f"h[{ix(2)}]",f"h[{ix(2)}]",f"c[{ix(2)}]",f"b[{ix(2)}]","s",f"(a {r.choice(['<','==','!=','>='])} d[7:0])","(|a)","(&d[3:0])","(!s)",f"(s && a[1])",f"$signed(g[{ix(1)}])"])
    def ix(w): return r.choice([f"a[{r.randrange(8-w+1)}+:{w}]", str(r.randrange(1<<w))])
    def i32(d=0):
        k=r.random()
        if d>2 or k<.2: return f"32'({leaf()})"
        if k<.6: return f"32'({i32(d+1)} {r.choice(['*','+','-','&','|','^','*','-'])} {i32(d+1)})"
        if k<.75: return f"32'({r.choice(['~','-'])}{i32(d+1)})"
        if k<.85: return f"32'({i32(d+1)} {r.choice(['<<','>>'])} {r.choice(['a[2:0]','a[4:0]','d[8:4]',str(r.randrange(32))])})"
        if k<.92: return f"(({bit(d+1)}) ? {i32(d+1)} : {i32(d+1)})"
        if k<.96: return f"32'({i32(d+1)} {r.choice(['/','%'])} (32'({leaf()}) | 32'd1))"
        return r.choice(["d[31:0]","32'd1","32'hffffffff","32'h80000000"])
    def bit(d=0):
        k=r.random()
        if k<.5: return f"{i32(d+1)} {r.choice(['<','>','<=','>=','==','!='])} {i32(d+1)}"
        if k<.7: return f"$signed({i32(d+1)}) {r.choice(['<','>','>='])} $signed({i32(d+1)})"
        if k<.85: return f"{wide(d+1)[0]} {r.choice(['<','>','=='])} {wide(d+1)[0]}"
        return leaf()+" != 0"
    def wide(d=0):
        x=i32(d+1); k=r.randrange(12); w=r.choice([64,64,64,40,33,96])
        return (f"{w}'({x})" if k<3 else f"({w}'({x}) + {w}'({i32(d+1)}))" if k==3 else f"{{{w-32}'(d), {x}}}" if k==4 else f"{w}'({{{x}, {i32(d+1)}}})" if k==5 else f"({w}'(d) - {w}'({x}))" if k==6
            else f"{w}'($signed({x}))" if k==7 else f"({w}'({x}) >> {r.choice(['a[3:0]','4','1'])})" if k==8 else f"({w}'({x}) << {r.choice(['a[4:0]','8','31'])})" if k==9 else f"({w}'({x}) * {w}'(d[31:0]))" if k==10 else f"({bit(d+1)} ? {w}'({x}) : {w}'(d))"),w
    for k in range(r.randrange(3,7)):
        x=f"o{k}"; j=r.random()
        if j<.55: e,w=wide()
        elif j<.7: e,w=bit(),1
        elif j<.85: e,w=f"d[6'({i32()}) & 6'd31 +: 4]",4
        else: e,w=i32(),32
        outs.append((x,w)); m=r.random()
        if m<.5: B.append(f"assign {x} = {e};")
        elif m<.8: B.append(f"always_ff @(posedge clk) {x} <= {e};")
        else: B.append(f"always_ff @(posedge clk) {x} <= {x} ^ {w}'({e});")
    p=", ".join(f"output logic [{w-1}:0] {x}" for x,w in outs)
    return f"//C clk=2@0\nmodule {name}(input clk, s, input [7:0] a, input [63:0] d, {p});\nlogic [15:0] h [4]; logic [7:0] c [4]; logic b [4]; logic signed [7:0] g [2];\nalways_ff @(posedge clk) begin h[a[3:2]] <= d[15:0]; c[a[1:0]] <= d[23:16]; b[a[5:4]] <= s; g[a[7]] <= d[7:0]; end\n"+"\n".join(B)+"\nendmodule\n"
