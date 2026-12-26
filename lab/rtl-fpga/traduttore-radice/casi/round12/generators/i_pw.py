def module(name, r):
    ws=[r.choice([2,3,4,8,16,31,32,33,64,65]) for _ in range(3)]; O=r.choice([4,8,16,32,40,64,80])
    b=lambda: r.choice(["s","s","u",f"$signed({ws[0]}'(s))","-s","~s","(s + s)","s[1:0]","$signed(s[1:0])","-1","2","4'sd15","-2",f"$signed(u)","(s >>> 1)"])
    e=lambda: r.choice(["e","e","v","v[1:0]","-1","-2","3","0","$signed(v)","$signed(v[1:0])","{1'b1, v}","(e + e)","-e"])
    def p(d=1):
        x=f"({b()} ** {e()})"
        for _ in range(r.choice([0,0,1,1,2])):
            x=r.choice([f"({x} + {b()})",f"({x} >>> {r.randrange(1,5)})",f"({x} >> {r.randrange(1,5)})",f"{r.choice([3,4,8,33,64])}'({x})",f"(~{x})",f"(-{x})",f"$signed({x})",f"$unsigned({x})",f"({x} * {b()})",f"({x} < {b()})",f"({x} == {b()} ? {x} : {b()})",f"{{{x}, 2'b01}}",f"({x} & u)",f"({x} ** 2)",f"({x} / 3)"])
        return x
    return f"module {name}(input clk, input signed [{ws[0]-1}:0] s, input [{ws[0]-1}:0] u, input signed [{ws[1]-1}:0] e, input [{ws[1]-1}:0] v, output logic {r.choice(['','signed '])}[{O-1}:0] y);\n{r.choice(['assign y = %s;','always_ff @(posedge clk) y <= %s;','always_comb begin y = %s; if (y[0]) y = y + 1; end'])%p()}\nendmodule\n"


make = module
