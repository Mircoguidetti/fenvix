"""lanes of one vector or table written by more processes at positions of 14 to 32 bits, with and without sign: the range comes from the comparisons, right ones and ones that do not close the range"""
def make(name,r):
    P=lambda *x:r.choice(x); w=P(14,16,20,32); sg=P("signed ","signed ",""); n=P(8,16,32,40,70); cut=sorted(r.sample(range(1,n),P(1,2))); cut=[0,*cut,n]; seq=P(0,1); arr=r.random()<.4; ew=P(1,5) if arr else 1; o="<=" if seq else "="; L=[]
    L.append(f"logic [{ew-1}:0] v [{n}];" if arr else f"logic [{n-1}:0] v;")
    for q,(lo,hi) in enumerate(zip(cut,cut[1:])):
        H=hi-1; x=f"x{q}"; src=P("a","b","{b[3:0], a[27:0]}","(a >>> 9)","32'(signed'(a[6:0]))","32'(a[5:0])"); L.append(f"wire {sg}[{w-1}:0] {x} = {src};"); ge=lambda: P(f"{x} >= {lo}",f"{x} > {lo-1}" if lo or sg else f"{x} >= {lo}",f"!({x} < {lo})",f"{lo} <= {x}",f"{x} >= {w}'{'s' if sg else ''}d{lo}"); le=lambda: P(f"{x} <= {H}",f"{x} < {hi}",f"!({x} > {H})",f"{hi} > {x}",f"!({x} >= {hi})")
        k=r.random(); bad=r.random()<.15; val=P("d","e[0]","^e","e[3:0]") if arr else P("d","e[1]","^b")
        clr=f"for (int j = {lo}; j < {hi}; j++) v[j] {o} {P('0','1','d')};"
        at=x; g1,g2=ge(),le()
        if bad: g1=P("1'b1",f"{x} != {lo}","d")
        w1=f"v[{at}] {o} {val};"
        if k<.3: st=f"if ({g1} && {g2}) {w1}"
        elif k<.5: st=f"if ({g1}) begin if ({g2}) {w1} else {P('','v[%d] %s 1;'%(lo,o))} end".replace("else  end","end")
        elif k<.65: st=f"if ({g2} & d) if ({g1}) {w1}"
        elif k<.75: st=f"if (!({g1})) begin end else if (!({g2})) begin end else {w1}"
        elif k<.85: st=f"if ({x} >= 0 && {x} < {hi-lo}) v[{x} + {lo}] {o} {val};"
        elif k<.93: st=f"if ({x} inside {{[{lo}:{H}]}}) {w1}"
        else: st=f"if ({g1} && {g2} && e[2] || {x} == {lo}) {w1}"
        L.append(f"always_ff @(posedge clk) if (rst) begin {clr} end else begin {st} end" if seq else f"always_comb begin {clr} {st} end")
    b=(n-1).bit_length(); L.append(f"assign y = v[{b}'(e) % {n}];" if arr else "assign y = v;")
    return "\n".join(["//C clk=2 rst",f"module {name}(input clk, rst, d, input signed [31:0] a, b, input [7:0] e, output [{ew if arr else n}-1:0] y);",*L,"endmodule",""])
