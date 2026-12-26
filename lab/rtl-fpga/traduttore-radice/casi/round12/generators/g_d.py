"""two or three clocks: gates, latches, dividers, iff, memories, asynchronous resets made of clocks, lanes of one vector in many processes"""
def make(name, r):
    n=r.choice([2,2,3]); ck=["ca","cb","cc"][:n]; per={"ca":r.choice(["2","4","4@1","6"]),"cb":r.choice(["6@1","2","10@3","4","6@2","8"]),"cc":r.choice(["10@1","14@3","4","6","12@5"])}
    L=["//C "+",".join(f"{c}={per[c]}" for c in ck),f"module {name}(input {', '.join(ck)}, input rst, en, te, input [7:0] a, b, output logic [7:0] o0, o1, o2, o3, output o4);"]
    bits=["en","te","a[0]","b[3]"]; clk=[*ck]; regs=["a","b"]; body=[]; k=0
    C=lambda: r.choice(clk)
    def bit(): return r.choice([*bits,*bits,r.choice(ck),f"({r.choice(bits)} {r.choice('&|^')} {r.choice(bits+ck)})",f"{r.choice(regs)}[{r.randrange(8)}]",f"!{r.choice(bits)}",f"m0[{r.choice(regs)}[1:0]][{r.randrange(8)}]",f"g1({r.choice(regs)}, {r.choice(bits)})"])
    def val(): return r.choice([*regs,f"({r.choice(regs)} {r.choice(['+','^','&','-'])} {r.choice(regs)})",f"m0[{r.choice(regs)}[1:0]]",f"{{{r.choice(regs)}[6:0], {bit()}}}",f"({bit()} ? {r.choice(regs)} : {r.choice(regs)})",f"{r.choice(regs)} + 1"])
    for i in range(r.randint(1,3)):
        q=r.random(); c=r.choice(ck)
        if q<.35: body.append(f"logic l{i}; always_latch if (!{c}) l{i} = {bit()}; wire gk{i} = {c} & l{i};"); clk.append(f"gk{i}"); bits.append(f"l{i}")
        elif q<.55: body.append(f"logic dv{i}; always_ff @({r.choice(['posedge','negedge'])} {c} or posedge rst) if (rst) dv{i} <= 0; else dv{i} <= ~dv{i};"); clk.append(f"dv{i}"); bits.append(f"dv{i}")
        elif q<.7: body.append(f"wire nk{i} = ~{c};"); clk.append(f"nk{i}")
        elif q<.85: body.append(f"logic l{i}{r.choice(['',' = 1'])}; always_latch if ({r.choice([c,'en',c+' & en'])}) l{i} = {bit()};"); bits.append(f"l{i}")
        else: body.append(f"logic sl{i}; always_ff @(posedge {c}) sl{i} <= {bit()}; wire mk{i} = sl{i} ? {c} : {r.choice(['~'+c,'1\'b0'])};"); clk.append(f"mk{i}")
    names=[f"r{i}" for i in range(r.randint(2,4))]; regs+=names
    ed=lambda:r.choice(["posedge","posedge","negedge"])
    iff=lambda:r.choice(["","",""," iff "+bit()])
    for v in names:
        q=r.random()
        if q<.3: body.append(f"always_ff @({ed()} {C()}{iff()} or posedge rst) if (rst) {v} <= {r.randrange(256)}; else if ({bit()}) {v} <= {val()};")
        elif q<.7: body.append(f"always_ff @({ed()} {C()}{iff()}) {r.choice(['',f'if ({bit()}) '])}{v} <= {val()};")
        elif q<.8: body.append(f"always_latch if ({r.choice(ck)}{r.choice([' & '+r.choice(bits),''])}) {v} = {r.choice(['a','b'])};")
        else: body.append(f"always_ff @(posedge {C()}) {v}[3:0] <= {val()}; always_ff @(negedge {C()}{iff()}) {v}[7:4] <= {r.choice(regs)}[3:0];")
        body.append(f"") ; body[-1]=f"logic [7:0] {v};"
    body.append(f"logic [7:0] m0 [4]; always_ff @({ed()} {C()}) if ({bit()}) m0[{r.choice(regs)}[1:0]]{r.choice(['','','[3:0]'])} <= {val()};")
    body.append(f"function automatic logic g1(input logic [7:0] x, input logic y); return ^x ^ (y & {r.choice(['x[2]',r.choice(ck),'1'])}); endfunction")
    W=r.choice([4,5,6]); body.append(f"logic [2:0][{W-1}:0] ln; for (genvar g = 0; g < 3; g++) always_ff @(posedge {C()}) if ({r.choice(regs)}[2:0] < {W} && b[g]) ln[g][{'a'}[2:0]] <= {bit()};" if False else f"logic [2:0][{W-1}:0] ln; for (genvar g = 0; g < 3; g++) always_ff @(posedge {C()}) if (a[2:0] < {W} && b[g]) ln[g][a[2:0]] <= {bit()};")
    body.append(f"assign o0 = {val()}; assign o1 = {val()}; assign o2 = ln[{r.choice(['0','1','2','b[0]'])}]; always_comb begin o3 = {val()}; if ({bit()}) o3 = {val()}; end assign o4 = {bit()};")
    decl=[x for x in body if x.startswith("logic [7:0] r") or x.startswith("logic [7:0] m0") or x.startswith("function")]; rest=[x for x in body if x not in decl]
    return "\n".join([*L,*[f"logic [7:0] {v};" for v in names],*[x for x in decl if not x.startswith("logic [7:0] r")],*rest,"endmodule"])+"\n"
