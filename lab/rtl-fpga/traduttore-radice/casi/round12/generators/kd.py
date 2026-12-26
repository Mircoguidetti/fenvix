"""one vector or array written by many processes, each one behind its own condition on the position; whole arrays written with '{...}; ports with a default connected to everything; reads past the end of wide things"""
from kit import K
def guard(k,x,w,lo,hi):
    """a condition that keeps x, of w bits, within lo..hi"""
    top=(1<<w)-1
    return k.p(f"{x} >= {lo} && {x} <= {hi}", f"{x} > {w}'d{lo-1} && {x} < {hi+1}" if lo and hi<top else f"{x} <= {hi} && !({x} < {lo})", f"{x} inside {{[{lo}:{hi}]}}", f"!({x} < {lo} || {x} > {hi})", f"({x} >= {w}'d{lo}) & ({x} <= {w}'d{hi}) & {k.p(*k.B)}")
def lanes(k):
    i=k.id("ln"); n=k.p(8,12,16,40,72); cut=sorted(k.r.sample(range(1,n),k.p(1,2,2))); cut=[0,*cut,n]; w=n.bit_length() if k.r.random()<.5 else (n-1).bit_length(); seq=k.p(0,0,1)
    arr=k.r.random()<.35; ew=k.p(1,4,8)
    k.body.append(f"logic [{n-1}:0] {i}v;" if not arr else f"logic [{ew-1}:0] {i}v [{n}];")
    for q,(lo,hi) in enumerate(zip(cut,cut[1:])):
        x=f"{i}x{q}"; k.body.append(f"wire {k.p('','signed ' if hi<=1<<(w-1) and 0 else '')}[{w-1}:0] {x} = {k.V(w)};"); L=lo; H=hi-1
        val=k.bit() if not arr else k.V(ew); c=k.ck(); form=k.p(0,1,2,3,4)
        clr=f"for (int j = {lo}; j < {hi}; j++) {i}v[j] {'<=' if seq else '='} {k.p('0','1',k.bit())};" if arr or k.r.random()<.5 else f"{i}v[{H}:{lo}] {'<=' if seq else '='} {k.V(hi-lo)};"
        o="<=" if seq else "="
        if form==0: st=f"if ({guard(k,x,w,lo,H)}) {i}v[{x}] {o} {val};"
        elif form==1: st=f"if ({x} < {hi-lo}) {i}v[{x} + {lo}] {o} {val};" if hi<(1<<w) else f"if ({guard(k,x,w,lo,H)}) {i}v[{x}] {o} {val};"
        elif form==2: st=f"if ({x} > {H}) begin end else if ({x} >= {lo}) {i}v[{x}] {o} {val};"
        elif form==3: st=f"for (int j = {lo}; j < {hi}; j++) if (j == {x}) {i}v[j] {o} {val};"
        else: st=f"case ({x}) {', '.join(str(z) for z in range(lo,hi))}: {i}v[{x}] {o} {val}; default: ; endcase"
        k.body.append((f"always_ff @(posedge {c}{' or posedge rst' if k.rst else ''}) if (rst) begin {clr} end else " if seq else "always_comb begin "+clr+" ")+st+("" if seq else " end"))
    if arr: k.body.append(f"wire [{ew-1}:0] {i}r = {i}v[{(n-1).bit_length()}'({k.E(6)}) % {n}]; wire [{ew-1}:0] {i}s = {i}v[{n-1}] ^ {i}v[{cut[1]}];"); k.add(i+"r",ew); k.add(i+"s",ew)
    else: k.add(i+"v",n)
def whole(k):
    i=k.id("wh"); n=k.p(2,4,5,8,16,40); lo=k.p(0,0,1,3); w=k.p(1,8,33); rg=k.p(f"[{lo}:{lo+n-1}]",f"[{lo+n-1}:{lo}]"); c=k.ck(); ix=[lo+x for x in k.r.sample(range(n),k.p(1,min(2,n)))]
    pat=lambda: k.p("'{default: "+k.p("'0","'1",f"{w}'({k.E(8)})")+"}", "'{"+", ".join(f"{x}: {w}'({k.E(8)})" for x in ix)+", default: "+k.p("'0",f"{w}'({k.E(8)})")+"}", "'{"+", ".join(f"{w}'({k.E(4)} + {x})" for x in range(n))+"}" if n<9 else "'{default: '1}")
    k.body.append(f"""logic [{w-1}:0] {i}m {rg}; logic [{w-1}:0] {i}t {rg}; always_ff @(posedge {c}{k.p(' or posedge rst','')}) if (rst) {i}m <= {k.p("'{default: '0}",pat())}; else if ({k.bit()}) {i}m <= {pat()}; else if ({k.bit()}) {i}m[{lo} + 32'({k.E(4)}) % {n}] <= {k.V(w)}; else if ({k.bit()}) {i}m <= {i}t;
always_comb begin {i}t = {k.p(pat(),i+'m')}; {k.p('',f'if ({k.bit()}) {i}t = {pat()};')} {i}t[{lo} + 32'({k.E(4)}) % {n}] = {k.V(w)}; end wire [{w-1}:0] {i}y = {i}t[{lo} + 32'({k.E(4)}) % {n}], {i}z = {i}m[{lo} + 32'({k.E(5)}) % {n}], {i}l = {i}m[$left({i}m)] ^ {i}t[$right({i}t)];""")
    k.add(i+"y",w); k.add(i+"z",w); k.add(i+"l",w)
def whole2(k):
    i=k.id("w2"); n,m=k.p(2,3,4),k.p(2,3); w=k.p(4,8); c=k.ck(); r1=k.p(f"[{n}]",f"[{n-1}:0]"); r2=k.p(f"[{m}]",f"[{m-1}:0]"); e=lambda: f"{w}'({k.E(6)})"
    row=lambda: k.p("'{default: "+e()+"}","'{"+", ".join(e() for _ in range(m))+"}","'{"+f"{k.r.randrange(m)}: {e()}, default: {e()}"+"}")
    mat=lambda: k.p("'{default: "+k.p("'0",e())+"}","'{"+", ".join(row() for _ in range(n))+"}","'{"+", ".join(row() for _ in range(n))+"}")
    k.body.append(f"""logic [{w-1}:0] {i}m {r1}{r2}; always_ff @({k.edge(c)}) if (rst) {i}m <= {mat()}; else begin if ({k.bit()}) {i}m <= {mat()}; if ({k.bit()}) {i}m[{k.r.randrange(n)}] <= {k.p(row(),f'{i}m[{k.r.randrange(n)}]')}; if ({k.bit()}) {i}m[32'({k.E(4)}) % {n}][32'({k.E(4)}) % {m}] <= {k.V(w)}; end
wire [{w-1}:0] {i}y = {i}m[32'({k.E(4)}) % {n}][32'({k.E(4)}) % {m}], {i}z = {i}m[0][{m-1}] ^ {i}m[{n-1}][0];""")
    k.add(i+"y",w); k.add(i+"z",w)
def dports(k):
    i=k.id("dp"); w=k.p(4,8); d=k.r.randrange(1,1<<w); c=k.ck(); dd=k.p(f"{w}'d{d}","'1")
    k.pre.append(f"""module b_{i} (input logic clk, input logic e = 1'b{k.p(0,1)}, input logic [{w-1}:0] x = {dd}, input logic r = 1'b0, output logic [{w-1}:0] y); {k.p(f'always_ff @(posedge clk) if (r) y <= x; else if (e) y <= y + x;', f'always_comb y = e ? x : ~x ^ {{{w}{{r}}}};', f'always_latch if (e) y = x;', f"logic [{w-1}:0] z = 3; always_ff @(posedge clk or posedge r) if (r) z <= '0; else z <= z ^ x; assign y = z + {w}'(e);")} endmodule
module m_{i} (input logic clk, input logic e = 1'b1, input logic [{w-1}:0] x = {dd}, output logic [{w-1}:0] y); b_{i} u(.clk{k.p(', .e',', .e(e)','')}{k.p(', .x',', .x(~x)','')}{k.p('',', .r(1\'b0)',', .r()')}, .y); endmodule""")
    s=k.p("wire","logic"); reg=k.r.random()<.5; ini=k.p("",f" = {k.r.randrange(1<<w)}")
    k.body.append((f"logic [{w-1}:0] {i}s{ini}; logic {i}e; always_ff @({k.edge(c)}) begin {i}s <= {k.V(w)}; {i}e <= {k.bit()}; end " if reg else f"wire [{w-1}:0] {i}s = {k.V(w)}; wire {i}e = {k.bit()}; ")+f"""wire [{w-1}:0] {i}y; {k.p('m_','b_')}{i} u_{i}(.clk({k.ck()}){k.p(f', .e({i}e)',f', .e({k.bit()})','')}, .x({k.p(i+'s',k.V(w))}), .y({i}y));""")
    k.add(i+"y",w); k.add(i+"s",w)
def past(k):
    i=k.id("pa"); w=k.p(65,72,100,128,33,64); s=k.p(4,8,16,32); b=(w-1).bit_length()+k.p(0,0,1); c=k.ck()
    g=k.p(f"if (32'({i}p) + {s} <= {w})", f"if ({i}p <= {w-s})", f"if ({i}p < {w-s+1} && {k.bit()})", f"if (!({i}p > {w-s}))")
    k.body.append(f"""logic [{w-1}:0] {i}q; logic [{b-1}:0] {i}p; logic [{s-1}:0] {i}y; assign {i}p = {k.V(b)}; always_ff @(posedge {c}{' or posedge rst' if k.rst else ''}) if (rst) {i}q <= '0; else {g} {i}q[{i}p +: {s}] <= {k.V(s)}; else {i}q <= {{{i}q[{w-2}:0], {k.bit()}}};
always_comb begin {i}y = {k.V(s)}; {g} {i}y = {i}q[{i}p +: {s}]; end""")
    k.add(i+"q",w); k.add(i+"y",s)
ALL=[lanes,lanes,lanes,whole,whole,whole2,whole2,dports,past,past]
def make(name,r): return K(name,r).text(ALL,2,5)
