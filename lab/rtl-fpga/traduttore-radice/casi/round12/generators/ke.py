"""forms of old and new chips: vectors that go up or that start below 0, arrays of instances, numbers with a comma in the parameters, asynchronous set and reset together, outputs on both edges, `disable`, whole arrays chosen by `?:`,
structs compared, functions declared inside of a generate, tasks that write what is around them, parameters that are arrays or types"""
from kit import K
def asc(k):
    i=k.id("as"); w=k.p(8,12,33); lo=k.p(0,0,-3,2); hi=lo+w-1; up=k.r.random()<.7; rg=f"[{lo}:{hi}]" if up else f"[{hi}:{lo}]"; s=k.p(2,3,4); ix=f"({lo} + int'({k.E(4)}) % {w-s+1})"; x=lo+k.r.randrange(w-s+1); y=lo+k.r.randrange(w-s+1); c=k.ck()
    f=lambda b: f"[{b}{{}}]"
    sel=lambda e: k.p(f"[{e} +: {s}]",f"[{e} + {s-1} -: {s}]"); con=lambda a: (f"[{a}:{a+s-1}]" if up else f"[{a+s-1}:{a}]")
    k.body.append(f"""logic {k.p('','signed ')}{rg} {i}v, {i}w; logic [0:3]{k.p('[0:4]','[4:0]')} {i}t; always_ff @(posedge {c}{' or posedge rst' if k.rst else ''}) if (rst) {i}v <= {k.p("'0","'1",k.r.randrange(200))}; else begin {i}v{sel(ix)} <= {k.V(s)}; if ({k.bit()}) {i}v{con(x)} <= {i}v{con(y)}; if ({k.bit()}) {i}v <= {i}v {k.p('<<','>>','>>>')} 1; {i}t[{k.V(2)[:0]}2'({k.E(4)})] <= {k.V(5)}; end
always_comb begin {i}w = {i}v; {i}w{con(y)} = {i}v{sel(ix)}; {i}w[{lo} + int'({k.E(4)}) % {w}] ^= {k.bit()}; end wire [{s-1}:0] {i}y = {i}w{sel(ix)}; wire [2:0] {i}z = {i}t[{k.p(0,3)}]{k.p('[1:3]','[1:3]') if '[0:4] '+i+'t' in k.body[-1] else '[3:1]'}; wire {i}b = {i}v[{lo}] ^ {i}t[1][{k.p(0,4)}];""") if False else None
    in_up=k.r.random()<.5
    k.body.append(f"""logic {k.p('','signed ')}{rg} {i}v, {i}w; logic [0:3]{'[0:4]' if in_up else '[4:0]'} {i}t; always_ff @(posedge {c}{' or posedge rst' if k.rst else ''}) if (rst) {i}v <= {k.p("'0","'1",k.r.randrange(200))}; else begin {i}v{sel(ix)} <= {k.V(s)}; if ({k.bit()}) {i}v{con(x)} <= {i}v{con(y)}; if ({k.bit()}) {i}v <= {i}v {k.p('<<','>>','>>>')} 1; {i}t[2'({k.E(4)})] <= {k.V(5)}; end
always_comb begin {i}w = {i}v; {i}w{con(y)} = {i}v{sel(ix)}; {i}w[{lo} + int'({k.E(4)}) % {w}] ^= {k.bit()}; end wire [{s-1}:0] {i}y = {i}w{sel(ix)}; wire [2:0] {i}z = {i}t[{k.p(0,3)}]{'[1:3]' if in_up else '[3:1]'}; wire {i}b = {i}v[{lo}] ^ {i}t[1][{k.p(0,4)}]; wire [{w-1}:0] {i}o = {i}w;""")
    k.add(i+"o",w); k.add(i+"y",s); k.add(i+"z",3); k.B.append(i+"b"); k.add(i+"b",1)
def insts(k):
    i=k.id("iv"); n=k.p(2,3,4); w=k.p(1,3,4); rg=k.p(f"[{n-1}:0]",f"[0:{n-1}]",f"[{n}:1]",f"[{n}]"); c=k.ck()
    k.pre.append(f"""module c_{i} #(parameter W = 1, parameter logic [W-1:0] R = 0) (input wire clk, rst, input wire [W-1:0] d, input wire ci, output reg [W-1:0] q, output wire co); always @(posedge clk{k.p(' or posedge rst','')}) if (rst) q <= R; else {{q}} <= d ^ {{W{{ci}}}}; assign co = &{{q, ci}}; endmodule""")
    k.body.append(f"""wire [{n*w-1}:0] {i}q; wire [{n}:0] {i}c; assign {i}c[0] = {k.bit()}; wire [{n*w-1}:0] {i}d = {k.V(n*w)}; c_{i} #(.W({w}), .R({k.p(0,1)})) u_{i} {rg} (.clk({c}), .rst(rst), .d({i}d), .ci({i}c[{n-1}:0]), .q({i}q), .co({i}c[{n}:1]));""")
    k.add(i+"q",n*w); k.add(i+"c",n+1)
def reals(k):
    i=k.id("re"); c=k.ck(); fq=k.p("50.0","12.5","3.3e0","100e6"); 
    k.pre.append(f"""module m_{i} #(parameter real F = 1.0, parameter real T = 0.5, parameter int unsigned HZ = 1000, BAUD = 115) (input clk, input logic [7:0] x, output logic [15:0] y, output logic p); localparam int D = {k.p('$rtoi(F * T)',"int'(F * T)","$rtoi($ceil(F / 7.0))","$floor(F * 0.13)")}; localparam int unsigned DIV = (HZ + BAUD / 2) / BAUD; localparam int CW = $clog2(DIV + 1); localparam logic [15:0] KK = {k.p("16'(D & 255)","D[15:0]","16'($rtoi(F) % 17)")}; logic [CW-1:0] n = '0; assign p = n == DIV - 1; always_ff @(posedge clk) n <= p ? '0 : n + 1'b1; always_ff @(posedge clk) if (p) y <= x * KK; {k.p('',"else y <= y >> 1;")} endmodule""")
    k.body.append(f"""wire [15:0] {i}y; wire {i}p; m_{i} #(.F({fq}), .T({k.p('0.5','1.25','2')}), .HZ({k.p(300,1000,700)}), .BAUD({k.p(100,115,99)})) u_{i}({c}, {k.V(8)}, {i}y, {i}p);"""); k.add(i+"y",16); k.B.append(i+"p"); k.add(i+"p",1)
def ddr(k):
    i=k.id("dd"); w=k.p(1,4); c=k.ck()
    k.body.append(f"""reg [{w-1}:0] {i}p, {i}n, {i}m; wire [{w-1}:0] {i}d = {k.V(w)}; always @(posedge {c}) begin {i}p <= {i}d; {k.p(f'{i}m <= {i}n;',f'{i}m <= {i}p;')} end always @(negedge {c}) {i}n <= {k.p(i+'d',i+'p','~'+i+'d')}; reg {i}t, {i}u; always @(posedge {c}) {i}t <= ~{i}u; always @(negedge {c}) {i}u <= {i}t ^ {k.bit()}; wire [{w-1}:0] {i}y = {i}t ? {i}p : {i}n; wire {i}x = {i}t ^ {i}u;"""); k.add(i+"y",w); k.add(i+"x",1); k.add(i+"m",w)
def setrst(k):
    i=k.id("sr"); w=k.p(1,4,8); c=k.ck(); a=k.r.random()<.5
    k.body.append(f"""reg [{w-1}:0] {i}q; wire {i}s = {k.p('en & rst','en && f','c[0] & c[1]')}; {f'always @(posedge {c} or posedge rst or posedge {i}s)' if a else f'always @(posedge {c} or negedge {i}rn or posedge {i}s)'} if ({'rst' if a else '!'+i+'rn'}) {i}q <= {k.p(0,1)}; else if ({i}s) {i}q <= '1; else if ({k.bit()}) {i}q <= {k.V(w)};""" if a else f"""reg [{w-1}:0] {i}q; wire {i}rn = ~rst; wire {i}s = {k.p('en & rst','en && f')}; always @(posedge {c} or negedge {i}rn or posedge {i}s) if (!{i}rn) {i}q <= {k.p(0,1)}; else if ({i}s) {i}q <= '1; else {i}q <= {k.V(w)};"""); k.add(i+"q",w)
def disab(k):
    i=k.id("ds"); w=k.p(6,8)
    k.body.append(f"""reg [{w-1}:0] {i}y; reg [3:0] {i}n; integer {i}k; always @* begin : {i}blk {i}n = 0; {i}y = {k.V(w)}; begin : {i}in for ({i}k = 0; {i}k < {w}; {i}k = {i}k + 1) begin : {i}it if ({i}y[{i}k]) disable {k.p(i+'in',i+'it',i+'blk')}; {i}n = {i}n + 1; end {i}y[0] = {k.bit()}; end if ({i}n == {k.p(0,2)}) disable {i}blk; {i}y = {i}y + {i}n; end"""); k.add(i+"y",w); k.add(i+"n",4)
def arrsel(k):
    i=k.id("aq"); n=k.p(2,3,4); w=k.p(4,8); c=k.ck()
    k.body.append(f"""typedef logic [{w-1}:0] {i}a [{n}]; {i}a {i}x, {i}y; logic {i}e; always_ff @(posedge {c}) if ({k.bit()}) {i}x <= {k.p(f'{k.bit()} ? {i}y : {i}x',i+'y')}; else {i}x[{k.r.randrange(n)}] <= {k.V(w)}; always_comb begin {i}y = {i}x; for (int j = 0; j < {n-1}; j++) {i}y[j] = {i}x[j+1]; {i}y[{n-1}] = {k.V(w)}; {i}e = {k.p(f'{i}x == {i}y',f'{i}x != {i}y')}; end wire [{w-1}:0] {i}z = {i}y[0], {i}w = {i}x[{n-1}];"""); k.add(i+"z",w); k.add(i+"w",w); k.B.append(i+"e"); k.add(i+"e",1)
def genfun(k):
    i=k.id("gf"); n=k.p(2,3,5); w=k.p(4,7); c=k.ck()
    k.body.append(f"""logic [{w-1}:0] {i}s [{n+1}]; assign {i}s[0] = {k.V(w)}; for (genvar g = {n}; g > 0; g -= 1) begin : {i}g localparam int M = g * {k.p(3,5)}; function automatic logic [{w-1}:0] st(input logic [{w-1}:0] x); return x * M + g; endfunction if (g == {n}) begin wire [{w-1}:0] t = st({i}s[{n}-g]); assign {i}s[g] = t; end else if (g == 1 && {n} > 2) assign {i}s[g] = {i}s[{n}] ^ st(M); else begin wire [{w-1}:0] x_ = g; logic [{w-1}:0] rr; always_ff @(posedge {c}) rr <= st({i}s[0] ^ x_); assign {i}s[g] = rr; end end wire [{w-1}:0] {i}y = {i}s[1] ^ {i}s[{n}];"""); k.add(i+"y",w)
def tasks(k):
    i=k.id("ts"); w=k.p(4,8); c=k.ck()
    k.body.append(f"""logic [{w-1}:0] {i}q, {i}p; logic [2:0] {i}n; task {k.p('automatic ','')}{i}up(input logic [{w-1}:0] v, input logic s); {i}q <= v; if (s) begin {i}n <= {i}n + 1; {i}p[0 +: 2] <= v[1:0]; end endtask task {i}cl; begin {i}n <= 0; {i}p <= {i}q; end endtask always_ff @(posedge {c}) if (rst) begin {i}cl; {i}q <= '0; end else if ({k.bit()}) {i}up({k.V(w)}, {k.bit()}); else case ({i}n) 3: {i}cl(); 4, 5: {i}up({i}p {k.p('+','^')} 1, 1); default: begin {i}up(.v({i}q >> 1), .s({k.bit()})); {i}p <= ~{i}p; end endcase"""); k.add(i+"q",w); k.add(i+"p",w); k.add(i+"n",3)
def parr(k):
    i=k.id("pp"); n=k.p(3,4); c=k.ck(); v=[k.r.randrange(1,9) for _ in range(n)]
    k.pre.append(f"""package z_{i}; typedef struct packed {{int unsigned w; logic [3:0] k; bit s;}} cf_t; localparam int L [{n}] = '{{{', '.join(map(str,v))}}}; function automatic int tot(int m); tot = 0; for (int j = 0; j < m; j++) tot += L[j]; endfunction localparam cf_t C = '{{w: tot({n}), k: 4'(tot(2) * 3), s: {k.p("1'b1","tot(1) > 3")}}}; endpackage
module m_{i} import z_{i}::*; #(parameter cf_t CF = C, parameter int P [{n}] = L, parameter type T = logic [CF.w-1:0]) (input logic clk, input T d, output T q, output logic [7:0] s); for (genvar g = 0; g < {n}; g++) begin : f localparam int B = tot(g); logic [P[g]-1:0] r; always_ff @(posedge clk) r <= d[B +: P[g]] {k.p('+ CF.k','^ P[g]','')}; if (CF.s) assign q[B +: P[g]] = r; else assign q[$bits(T) - B - 1 -: P[g]] = ~r; end always_comb begin s = 0; foreach (P[j]) s += 8'(P[j]) * q[j]; end endmodule""")
    t=sum(v); k.body.append(f"""wire [{t-1}:0] {i}q; wire [7:0] {i}s; m_{i} {k.p('',f'#(.CF(z_{i}::cf_t' + "'{w: " + f'{t}, k: 5, s: 0' + "}))")} u_{i}(.clk({c}), .d({k.V(t)}), .q({i}q), .s({i}s));"""); k.add(i+"q",t); k.add(i+"s",8)
def structs(k):
    i=k.id("sx"); c=k.ck()
    k.body.append(f"""typedef struct packed {{logic [3:0] a; logic signed [3:0] b; logic [1:0][1:0] c;}} {i}t; function automatic {i}t {i}mk(input logic signed [3:0] x, {i}t o); {i}mk = o; {i}mk.b = x {k.p('+','-','*')} o.b; if (o.b < x) {i}mk.c[o.c[0][0]] = 2'(x); endfunction {i}t {i}p, {i}q; {i}t [1:0] {i}h; always_ff @(posedge {c}) begin {i}p <= {i}mk({k.V(4)}, {i}q); if ({i}p == {i}q) {i}q <= {{{k.V(4)[:0]}4'({k.E(4)}), 4'({k.E(4)}), 4'({k.E(4)})}}; else {i}q <= {k.bit()} ? {i}p : {i}mk(-2, {i}h[0]); {i}h <= {{{i}h[0], {i}p}}; end wire signed [3:0] {i}b = {i}q.b >>> {i}q.c[1][0]; wire [11:0] {i}r = {i}h[1]; wire {i}e = {i}h[0] != {i}h[1] && {i}p.b > {i}q.b;"""); k.add(i+"b",4,True); k.add(i+"r",12); k.B.append(i+"e"); k.add(i+"e",1)
ALL=[asc,asc,insts,reals,ddr,setrst,disab,arrsel,genfun,tasks,parr,structs]
def make(name,r): return K(name,r).text(ALL,3,6)
