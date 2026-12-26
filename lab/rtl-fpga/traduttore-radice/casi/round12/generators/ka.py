"""datapaths of real chips: ALU with a decoder of packed unions, FIR, CORDIC, ECC, CRC, float add, Booth, BCD, dividers, square root, barrel shifters, trees made by recursion, sorting networks"""
from kit import K
def alu(k):
    i=k.id("alu"); w=k.p(16,32,33,64); r=k.id("q"); sh={16:4,32:5,33:6,64:6}[w]
    k.pre.append(f"""package pk_{i}; typedef enum logic [2:0] {{ADD={k.p(0,1)}, SUB={k.p(2,3)}, SRA=4, MULH=5, SLT=6, DIV=7}} op_e;
typedef struct packed {{logic [6:0] f7; logic [4:0] rs2, rs1; logic [2:0] f3; logic [4:0] rd; logic [6:0] opc;}} r_t; typedef struct packed {{logic signed [11:0] imm; logic [4:0] rs1; logic [2:0] f3; logic [4:0] rd; logic [6:0] opc;}} i_t;
typedef union packed {{r_t r; i_t i; logic [31:0] w; logic [3:0][7:0] b;}} ins_t;
function automatic logic signed [{w-1}:0] imm(ins_t x); unique case (x.r.opc[6:5]) 2'b00: return {w}'(x.i.imm); 2'b01: return {w}'(signed'({{x.r.f7, x.r.rd}})); 2'b10: return {{{{{w-13}{{x.w[31]}}}}, x.w[7], x.w[30:25], x.w[11:8], 1'b0, 1'b0}}; default: return {w}'($signed(x.w[31:20]) >>> x.b[0][1:0]); endcase endfunction endpackage""")
    a,b=k.V(w),k.V(w); ins=f"{{{k.V(16)[:0]}16'({k.E(16)}), 16'({k.E(16)})}}"
    k.body.append(f"""pk_{i}::ins_t {i}n; pk_{i}::op_e {i}o; logic signed [{w-1}:0] {i}a, {i}b, {i}y, {i}m; logic [{2*w-1}:0] {i}p;
assign {i}n = {ins}; assign {i}o = pk_{i}::op_e'({i}n.r.f3); assign {i}a = {a}; assign {i}m = pk_{i}::imm({i}n); assign {i}b = {i}n.w[{k.r.randrange(32)}] ? {i}m : {b};
assign {i}p = {k.p(f"{2*w}'({i}a) * {2*w}'({i}b)", f"$signed({{{{{w}{{{i}a[{w-1}]}}}}, {i}a}}) * $signed({{{w}'d0, {i}b}})", f"{i}a * {i}b")};
always_comb begin import pk_{i}::*; {i}y = 'x; {k.p('unique ','priority ','')}case ({i}o) ADD: {i}y = {i}a + {i}b; SUB: {i}y = {i}a - {i}b; SRA: {i}y = {i}a >>> {i}b[{sh-1}:0]; MULH: {i}y = {i}p[{2*w-1}:{w}]; SLT: {i}y = {w}'({i}a < {i}b);
 DIV: {i}y = ({i}b == 0) ? '1 : {k.p(f"{i}a / {i}b", f"{i}a % {i}b", f"$unsigned({i}a) / $unsigned({i}b)")}; default: {i}y = {i}m ^ {{{w}{{{i}n.i.f3[0]}}}}; endcase end""")
    k.add(i+"y",w,True); k.add(i+"m",w,True)
def fir(k):
    i=k.id("fir"); n=k.p(3,4,5); cw=k.p(6,8,10); acc=8+cw+k.p(0,2,3); ow=k.p(6,8,12); fr=k.p(1,3,4); c=k.ck()
    co=", ".join(k.p(f"-{cw}'sd{k.r.randrange(1,1<<cw-1)}",f"{cw}'sd{k.r.randrange(1<<cw-1)}") for _ in range(n))
    k.body.append(f"""localparam logic signed [{cw-1}:0] {i}C [{n}] = '{{{co}}}; logic signed [7:0] {i}d [{n}]; logic signed [{acc-1}:0] {i}s; logic signed [{ow-1}:0] {i}y;
function automatic logic signed [{ow-1}:0] {i}sat(input logic signed [{acc-1}:0] x); logic signed [{acc-1}:0] t; localparam logic signed [{acc-1}:0] MX = (1 <<< ({ow-1})) - 1, MN = -(1 <<< ({ow-1}));
 t = (x + {acc}'(1 <<< ({fr-1}))) >>> {fr}; if (t > MX) return MX[{ow-1}:0]; else if (t < MN) return MN[{ow-1}:0]; return t[{ow-1}:0]; endfunction
always_ff @({k.edge(c)}) if ({k.bit()}) begin for (int j = {n-1}; j > 0; j--) {i}d[j] <= {i}d[j-1]; {i}d[0] <= {k.V(8)}; end
always_comb begin {i}s = '0; for (int j = 0; j < {n}; j++) {k.p(f'{i}s += {i}d[j] * {i}C[j];', f"{i}s = {i}s + {acc}'({i}d[j] * {i}C[j]);", f"{i}s += {acc}'({i}d[j]) * {acc}'({i}C[j]);", f'if ({i}d[j][7]) {i}s -= -{i}d[j] * {i}C[j]; else {i}s += {i}d[j] * {i}C[j];')} end
always_ff @(posedge {c}) {i}y <= {i}sat({i}s);""")
    k.add(i+"y",ow,True); k.add(i+"s",acc,True)
def cordic(k):
    i=k.id("cor"); n=k.p(3,4,6); w=k.p(10,12,18)
    k.body.append(f"""logic signed [{w-1}:0] {i}x [0:{n}], {i}y [0:{n}], {i}z [{n+1}]; localparam bit [{n*8-1}:0] {i}A = {n*8}'h{k.r.randrange(1<<n*8):x};
assign {i}x[0] = {k.V(w)}; assign {i}y[0] = {k.V(w)}; assign {i}z[0] = {k.V(w)};
for (genvar g = 0; g < {n}; g++) begin : {i}g wire d = {k.p(f'{i}z[g][{w-1}]', f'{i}z[g] < 0', f'({i}y[g] >= 0)')}; wire signed [{w-1}:0] sx = {i}x[g] >>> g, sy = {i}y[g] >>> g;
 {k.p('assign','always_comb')} {i}x[g+1] = d ? {i}x[g] + sy : {i}x[g] - sy; assign {i}y[g+1] = d ? {i}y[g] - sx : {i}y[g] + sx; assign {i}z[g+1] = {i}z[g] {k.p('+','-')} (d ? $signed({{1'b0, {i}A[8*g +: 8]}}) : -$signed({{1'b0, {i}A[8*g +: 8]}})); end
wire signed [{w-1}:0] {i}ox = {i}x[{n}], {i}oy = {i}y[{n}] + {i}z[{n}];""")
    k.add(i+"ox",w,True); k.add(i+"oy",w,True)
def ecc(k):
    i=k.id("ecc"); d=k.p(8,11,26); p={8:4,11:4,26:5}[d]; n=d+p; f=k.p("$onehot(j)","((j & (j - 1)) == 0)","$countones(j) == 1")
    k.body.append(f"""function automatic logic [{n}:1] {i}enc(input logic [{d-1}:0] x); int t; t = 0; {i}enc = '0; for (int j = 1; j <= {n}; j++) if (!({f})) begin {i}enc[j] = x[t]; t++; end
 for (int q = 0; q < {p}; q++) begin logic e; e = 0; for (int j = 1; j <= {n}; j++) if (j[q]) e ^= {i}enc[j]; {i}enc[1 << q] = e; end endfunction
logic [{n}:1] {i}w, {i}r; logic [{p-1}:0] {i}s; logic [{d-1}:0] {i}o; assign {i}w = {i}enc({k.V(d)}); always_comb begin {i}r = {i}w; {k.p(f"if ({k.bit()}) {i}r[(5'({k.E(4)}) % {n}) + 1] ^= 1'b1;", f"{i}r ^= {n}'(1) << (({k.E(4)}) & 7);")}
 {i}s = '0; for (int j = 1; j <= {n}; j++) if ({i}r[j]) {i}s ^= {p}'(j); end
always_comb begin automatic int t = 0; automatic logic [{n}:1] z = {i}r; if ({i}s != 0 && {i}s <= {n}) z[{i}s] = ~z[{i}s]; for (int j = 1; j <= {n}; j++) begin if ({f}) continue; {i}o[t++] = z[j]; end end""")
    k.add(i+"s",p); k.add(i+"o",d); k.add(i+"w",n)
def crc(k):
    i=k.id("crc"); w=k.p(8,16,32); dw=k.p(4,8,16); c=k.ck(); poly=k.r.randrange(1<<w)|1; ref=k.p(0,1)
    k.body.append(f"""function automatic logic [{w-1}:0] {i}f(logic [{w-1}:0] c, logic [{dw-1}:0] d); localparam logic [{w-1}:0] P = {w}'h{poly:x}; for (int j = {k.p(f'{dw-1}; j >= 0; j--', f'0; j < {dw}; j++')}) begin automatic logic fb = c[{'0' if ref else w-1}] ^ d[j]; c = {'c >> 1' if ref else 'c << 1'}; if (fb) c ^= P; end return c; endfunction
logic [{w-1}:0] {i}q = '1; logic [{w-1}:0] {i}y; wire [{dw-1}:0] {i}d = {k.V(dw)}; always_ff @({k.edge(c)}{' or posedge rst' if k.rst else ''}) if (rst) {i}q <= '1; else if ({k.bit()}) {i}q <= {i}f({i}q, {k.p(i+'d', f'{{<<{{{i}d}}}}', f'{{<<{k.p(2,4)}{{{i}d}}}}')});
assign {i}y = {k.p(f'~{i}q', f'{{<<{{{i}q}}}}', f'{{<<8{{{i}q}}}}', f'{{>>{{{i}q}}}}')};""")
    k.add(i+"q",w); k.add(i+"y",w)
def fadd(k):
    i=k.id("fp"); e,m=k.p((4,3),(5,10),(8,7)); w=1+e+m
    k.pre.append(f"""package pk_{i}; typedef struct packed {{logic s; logic [{e-1}:0] e; logic [{m-1}:0] m;}} fp_t; endpackage
module m_{i} import pk_{i}::*; (input fp_t a, b, output fp_t y, output logic inexact); localparam int G = 3; typedef logic [{m+1+3}:0] ext_t; ext_t ma, mb, sm; logic [{e}:0] d; fp_t hi, lo; logic st; int lz; logic [{e}:0] ex;
always_comb begin {{hi, lo}} = ({{a.e, a.m}} >= {{b.e, b.m}}) ? {{a, b}} : {{b, a}}; d = hi.e - lo.e; ma = {{1'b0, |hi.e, hi.m, 3'b0}}; mb = {{1'b0, |lo.e, lo.m, 3'b0}}; st = 0;
 if (d >= {m+4}) begin st = |mb; mb = '0; end else begin for (int j = 0; j < d; j++) begin st |= mb[0]; mb >>= 1; end end mb[0] |= st;
 sm = (hi.s ^ lo.s) ? ma - mb : ma + mb; ex = {{1'b0, hi.e}}; lz = 0;
 if (sm[$bits(sm)-1]) begin sm = {{1'b0, sm[$high(sm):2], |sm[1:0]}}; ex++; end else begin for (int j = $high(sm) - 1; j >= 0; j--) if (sm[j]) begin lz = $high(sm) - 1 - j; break; end if (lz < ex) begin sm <<= lz; ex -= lz[{e}:0]; end else begin sm = ex == 0 ? sm : sm << (ex - 1); ex = 0; end end
 inexact = |sm[G-1:0]; if (sm[G-1] && (|sm[G-2:0] || sm[G])) sm += 1 << G; if (sm[$bits(sm)-1]) ex += 1'b1;
 y = '{{s: hi.s & |sm, e: ex[{e-1}:0], m: sm[G +: {m}]}}; if (&ex[{e-1}:0]) y.m = '0; end endmodule""")
    k.body.append(f"logic [{w-1}:0] {i}a, {i}b; pk_{i}::fp_t {i}t; wire [{w-1}:0] {i}y = {i}t; logic {i}x; assign {i}a = {k.V(w)}; assign {i}b = {k.V(w)}; m_{i} u_{i}(.a({i}a), .b({i}b), .y({i}t), .inexact({i}x));")
    k.add(i+"y",w); k.add(i+"x",1); k.B.append(i+"x")
def booth(k):
    i=k.id("bt"); w=k.p(6,8,12,16)
    k.body.append(f"""logic signed [{w-1}:0] {i}a, {i}b; logic signed [{2*w-1}:0] {i}p; assign {i}a = {k.V(w)}; assign {i}b = {k.V(w)};
always_comb begin logic signed [{w}:0] pp; logic [{w}:0] y; {i}p = 0; y = {{{i}b, 1'b0}}; for (int j = 0; j < {w}; j += 2) begin case (y[j +: 3]) 3'b001, 3'b010: pp = {i}a; 3'b011: pp = {i}a <<< 1; 3'b100: pp = -({w+1}'({i}a) <<< 1); 3'b101, 3'b110: pp = -{i}a; default: pp = '0; endcase {i}p += {2*w}'(pp) <<< j; end end""")
    k.add(i+"p",2*w,True)
def bcd(k):
    i=k.id("bcd"); w=k.p(6,8,13); n=k.p(3,4)
    k.body.append(f"""logic [{n-1}:0][3:0] {i}d; {k.p(f'''always_comb begin {i}d = '0; for (int j = {w-1}; j >= 0; j--) begin foreach ({i}d[g]) if ({i}d[g] >= 5) {i}d[g] += 4'd3; {i}d = {{{i}d[{n-1}:0], 1'(({k.V(w)}) >> j)}}; end end''', f'''always_comb begin automatic logic [{w-1}:0] v = {k.V(w)}; {i}d = '0; for (int g = 0; g < {n}; g++) begin {i}d[g] = 4'(v % 10); v /= 10; end end''')}""")
    k.body.append(f"wire [{4*n-1}:0] {i}e = {i}d;"); k.add(i+"e",4*n)
def divr(k):
    i=k.id("dv"); w=k.p(6,8,16,34); c=k.ck(); sg=k.p(0,1)
    k.body.append(f"""typedef enum {k.p('logic [1:0]','int','bit [2:0]')} {{{i}IDLE, {i}RUN, {i}FIX}} {i}t; {i}t {i}st; logic [{w-1}:0] {i}n, {i}d, {i}q; logic [{w}:0] {i}r; logic [$clog2({w}+1)-1:0] {i}k; logic {i}s, {i}v;
always_ff @(posedge {c}{' or posedge rst' if k.rst else ''}) if (rst) begin {i}st <= {i}IDLE; {{{i}n, {i}d, {i}q, {i}r, {i}k, {i}s, {i}v}} <= '0; end else begin automatic logic [{w}:0] t; {i}v <= 1'b0; {k.p('unique ','')}case ({i}st)
 {i}IDLE: if ({k.bit()}) begin logic signed [{w-1}:0] x, y; x = {k.V(w)}; y = {k.V(w)}; {i}s <= x[{w-1}] ^ y[{w-1}]; {i}n <= {'x < 0 ? -x : x' if sg else 'x'}; {i}d <= {'y < 0 ? $unsigned(-y) : $unsigned(y)' if sg else 'y'}; {i}r <= 0; {i}q <= '0; {i}k <= {w}; {i}st <= {i}RUN; end
 {i}RUN: begin t = {{{i}r[{w-1}:0], {i}n[{w-1}]}} - {i}d; {i}n <= {i}n << 1; if (t[{w}]) begin {i}r <= {{{i}r[{w-1}:0], {i}n[{w-1}]}}; {i}q <= {{{i}q[{w-2}:0], 1'b0}}; end else begin {i}r <= t; {i}q <= {{{i}q[{w-2}:0], 1'b1}}; end if ({k.p(f'{i}k == 1', f'--{i}k == 0' if 0 else f'({i}k - 1) == 0')}) {i}st <= {i}FIX; {i}k <= {i}k - 1'b1; end
 {i}FIX: begin {f'if ({i}s) {i}q <= -{i}q;' if sg else ''} {i}v <= 1; {i}st <= {i}IDLE; end default: {i}st <= {i}IDLE; endcase end""")
    k.add(i+"q",w); k.add(i+"r",w+1); k.B.append(i+"v"); k.add(i+"v",1,False,False)
def sqrt(k):
    i=k.id("sq"); w=k.p(8,12,16,40); h=w//2
    k.body.append(f"""function {k.p('automatic ','')}logic [{h-1}:0] {i}f(input logic [{w-1}:0] x); logic [{w-1}:0] rem, bitv, res; begin rem = x; res = 0; bitv = {w}'(1) << {w-2}; for (int j = 0; j < {h}; j = j + 1) begin if (rem >= res + bitv) begin rem -= res + bitv; res = (res >> 1) + bitv; end else res = res >> 1; bitv >>= 2; end {i}f = res[{h-1}:0]; end endfunction
wire [{h-1}:0] {i}y = {i}f({k.V(w)});""")
    k.add(i+"y",h)
def barrel(k):
    i=k.id("br"); l=k.p(3,4,5,7); w=1<<l
    k.body.append(f"""logic [{l}:0][{w-1}:0] {i}s; logic [{l-1}:0] {i}a; assign {i}a = {k.V(l)}; assign {i}s[0] = {k.V(w)}; for (genvar g = 0; g < {l}; g++) begin : {i}g if ({k.p('g % 2 == 0','1','g < 2')}) begin : t assign {i}s[g+1] = {i}a[g] ? {{{i}s[g][{w-1}-(1<<g):0], {i}s[g][{w-1} -: (1 << g)]}} : {i}s[g]; end else begin : f assign {i}s[g+1] = ({i}s[g] << ({i}a[g] << g)) | ({i}s[g] >> ({w} - ({i}a[g] << g))); end end
wire [{w-1}:0] {i}y = {i}s[{l}]; wire [{w-1}:0] {i}z = {w}'({{{i}s[0], {i}s[0]}} >> {i}a); wire {i}e = {i}y == {w}'(({{{i}s[0], {i}s[0]}} << {i}a) >> {w});""")
    k.add(i+"y",w); k.add(i+"z",w); k.add(i+"e",1); k.B.append(i+"e")
def tree(k):
    i=k.id("tr"); n=k.p(5,8,13); w=k.p(4,6); sg=k.p("signed ","")
    comb=k.p("x + y","x > y ? x : y","x ^ y","(x < y) ? y - x : x")
    k.pre.append(f"""module m_{i} #(parameter int N = 4, parameter int W = 4, localparam int OW = W + $clog2(N)) (input logic {sg}[W-1:0] d [N], output logic {sg}[OW-1:0] y);
 if (N == 1) begin : l assign y = d[0]; end else begin : s localparam int L = N / 2, R = N - L; logic {sg}[W-1:0] dl [L]; logic {sg}[W-1:0] dr [R]; logic {sg}[W+$clog2(L)-1:0] x_; logic {sg}[W+$clog2(R)-1:0] y_; wire {sg}[OW-1:0] x = x_, y0 = y_;
 always_comb begin foreach (dl[j]) dl[j] = d[j]; foreach (dr[j]) dr[j] = d[L + j]; end m_{i} #(.N(L), .W(W)) a(.d(dl), .y(x_)); m_{i} #(R, W) b(dr, y_); assign y = {comb.replace('y','y0')}; end endmodule""")
    ow=w+(n-1).bit_length()
    k.body.append(f"logic {sg}[{w-1}:0] {i}d [{n}]; always_comb foreach ({i}d[j]) {i}d[j] = {w}'(({k.V(w*2)}) >> (j % {w})) ^ {w}'(j); wire {sg}[{ow-1}:0] {i}y; m_{i} #(.N({n}), .W({w})) u_{i}(.d({i}d), .y({i}y));")
    k.add(i+"y",ow,bool(sg))
def sort(k):
    i=k.id("so"); n=k.p(4,5,6); w=k.p(4,8); sg=k.p("signed ","")
    k.body.append(f"""typedef struct packed {{logic {sg}[{w-1}:0] key; logic [2:0] id;}} {i}t; {i}t {i}v [{n}]; {i}t [{n-1}:0] {i}o;
function automatic void {i}cs(inout {i}t x, inout {i}t y); if (x.key > y.key) begin {i}t t; t = x; x = y; y = t; end endfunction
always_comb begin for (int j = 0; j < {n}; j++) {i}v[j] = '{{key: {w}'(({k.V(16)}) >>> j), id: 3'(j)}}; for (int p = 0; p < {n}; p++) for (int j = p % 2; j + 1 < {n}; j += 2) {i}cs({i}v[j], {i}v[j+1]); for (int j = 0; j < {n}; j++) {i}o[j] = {i}v[j]; end
wire {sg}[{w-1}:0] {i}m = {i}o[{n//2}].key; wire [2:0] {i}n = {i}o[{k.r.randrange(n)}].id;""")
    k.add(i+"o",n*(w+3)); k.add(i+"m",w,bool(sg)); k.add(i+"n",3)
def acc(k):
    i=k.id("ac"); w=k.p(40,65,72,130); c=k.ck()
    k.body.append(f"""logic {k.p('','signed ')}[{w-1}:0] {i}q; always_ff @(posedge {c}{' or posedge rst' if k.rst else ''}) if (rst) {i}q <= {k.p("'0","'1",f"{w}'h89abcdef")}; else if ({k.bit()}) {i}q <= {i}q {k.p('+','-','^')} {w}'({k.E(16)}) {k.p('*','+')} {k.E(8)}; else if ({k.bit()}) {i}q <= {k.p(f'{{{i}q[0], {i}q[{w-1}:1]}}', f'{i}q >>> {k.V(3)}', f'{i}q * 3', f'-{i}q', f'{i}q / 7')};
wire [31:0] {i}h = {i}q[{k.p(f"{w-1} -: 32", "4 +: 32", f"(4'({k.E(4)}) & 7) +: 32")}]; wire {i}g = {i}q {k.p('<','>=','==')} {{{i}h, 8'h1}};""")
    k.add(i+"q",w); k.add(i+"h",32); k.B.append(i+"g"); k.add(i+"g",1)
ALL=[alu,alu,fir,cordic,ecc,crc,fadd,booth,bcd,divr,sqrt,barrel,tree,sort,acc]
def make(name,r): return K(name,r).text(ALL)
