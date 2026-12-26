def gen(name,r):
    n=r.choice([2,3,4]); B=[]; sig={}   # known signals: name -> width
    pool=[("a",1),("g",1),("d[0]",1),("d[1]",1),("d[2]",1),("q[0]",1),("q[1]",1),("r2",1)]; lat=[]; out=[]
    def pick(): return r.choice(pool)[0]
    for k in range(n+r.choice([2,3,4,5])):
        c=r.random()
        if c<.45 or k==0:
            en=r.choice(["!clk","clk",f"!clk & {pick()}",f"clk & {pick()}",pick(),f"!clk | {pick()}",f"{pick()} & {pick()}","!clk2",f"clk2 & {pick()}"])
            if r.random()<.6: B.append(f"wire e{k} = {en};"); g=f"e{k}"; pool+=[(g,1)]*2
            else: g=en
            dt=r.choice([pick(),f"{pick()} ^ {pick()}",f"{pick()} & {pick()}",f"~{pick()}"])
            if r.random()<.25: B.append(f"wire l{k}; lat u{k}(.e({g}), .d({dt}), .q(l{k}));")
            else: B.append(f"logic l{k}; {r.choice(['always_latch','always @*'])} if ({g}) l{k} {r.choice(['=','='])} {dt};")
            pool+=[(f"l{k}",1)]*2; lat.append(f"l{k}")
        else:
            m=r.randint(2,4); xs=[r.choice(pool[4:])[0] for _ in range(m)]; w=m
            how=r.randrange(5)
            if how==0: B.append(f"wire [{m-1}:0] s{k} = {{{', '.join(xs)}}};")
            elif how==1: B.append(f"wire [{m-1}:0] s{k}; "+" ".join(f"assign s{k}[{i}] = {x};" for i,x in enumerate(xs)))
            elif how==2: B.append(f"wire [{m-1}:0] s{k}; pass #({m}) p{k}({{{', '.join(xs)}}}, s{k});")
            elif how==3: B.append(f"logic [{m-1}:0] s{k}; always_comb begin s{k} = 0; "+" ".join(f"s{k}[{i}] = {x};" for i,x in enumerate(xs))+" end")
            else: B.append(f"struct packed {{{' '.join(f'logic f{i};' for i in range(m))}}} s{k}; assign s{k} = {{{', '.join(xs)}}};")
            pool+=[(f"s{k}.f{i}" if how==4 else f"s{k}[{i}]",1) for i in range(m)]; out.append(f"s{k}")
    B.append(f"always_ff @({r.choice(['posedge clk','negedge clk','posedge clk2'])}) q <= {{q[2:0] ^ d[2:0], {pick()} ^ {pick()}}};")
    B.append(f"always_ff @(posedge {r.choice(['clk','clk2',pick() if r.random()<.5 else 'clk'])}) r2 <= {pick()} ^ r2;")
    r.shuffle(B)
    outs=out+lat; return f"""module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lat(input e, d, output logic q); always_latch if (e) q = d; endmodule
module {name}(input clk, input clk2, input a, input g, input [2:0] d, output logic [3:0] q, output logic r2, output [31:0] y);
 """+"\n ".join(B)+f"\n assign y = {{{', '.join(outs)}}};\nendmodule\n"
def make(name,r): return "//C " + r.choice(("clk=2,clk2=6", "clk=2,clk2=2", "clk=2,clk2=4@1", "clk=2,clk2=6@1")) + "\n" + gen(name,r)
