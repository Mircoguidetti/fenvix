def module(name, r):
    W=r.choice([3,4,6,8,8,12,32,40]); sg=r.random()<.3
    K=[f"localparam logic {r.choice(['','signed '])}[{r.choice([3,4,7])}:0] P{i} = {r.choice([5,9,12,15,200])};" for i in range(2)]+[f"localparam int I{i} = {r.choice([3,100000,-2,70])};" for i in range(2)]+[f"parameter Q0 = {r.choice([5,'4d9'.replace('d',chr(39)+'d'),'-1'])};"]
    def e(d):
        if d<=0: return r.choice(["P0","P1","I0","I1","Q0",f"{r.choice([3,4,5,8])}'{r.choice(['d','sd'])}{r.randrange(1,8)}",str(r.randrange(1,20)),"'1" if r.random()<.1 else "4'hf"])
        o=r.randrange(9)
        if o<4: return f"({e(d-1)} {r.choice(['+','-','*','&','|','^','+','-'])} {e(d-1)})"
        if o==4: return f"({r.choice(['~','-','~','!'])}{e(d-1)})"
        if o==5: return f"({e(d-1)} {r.choice(['>>','<<','>>>'])} {r.randrange(4)})"
        if o==6: return f"({e(d-1)} {r.choice(['<','>','==','>='])} {e(d-1)} ? {e(d-1)} : {e(d-1)})"
        if o==7: return r.choice([f"{{{e(0)[:0]}P0, 2'b01}}","$clog2(I1 + 3)","$bits(P0)","P0[2:1]","$signed(P1)","$unsigned(P0)",f"{r.choice([4,6,9])}'({e(d-1)})"])
        return e(d-1)
    n=3
    return f"module {name}(input clk, "+", ".join(f"output [47:0] y{i}" for i in range(n))+");\n"+"\n".join(K)+"\n"+"\n".join(f"typedef enum logic {'signed ' if sg else ''}[{W-1}:0] {{A{i} = {e(r.choice([1,2]))}}} t{i}; assign y{i} = A{i};" for i in range(1))+"\n"+"".join(f"assign y{i} = 0;" for i in range(1,n))+"\nendmodule\n"


make = module
