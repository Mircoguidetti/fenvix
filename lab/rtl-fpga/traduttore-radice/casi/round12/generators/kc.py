"""the language as people write it: assignments inside of expressions, ++ and op=, loops with break, continue and return, enum methods, array queries, nested types, static variables, defaults of ports and arguments, x and z digits, casts with sign,
generate with case and strings, unions of structs, arrays of interfaces, functions of functions, streaming to and from structs, wide numbers"""
from kit import K
def loops(k):
    i=k.id("lo"); w=k.p(8,12,16); W=w.bit_length()
    kind=k.p(0,1,2,3,4,5)
    if kind==0: b=f"for (int j = 0, q = {w-1}; j < q; j++, q--) begin if ({i}a[j] == {i}a[q]) continue; {i}y[j] = {i}a[q]; {i}y[q] = {k.bit()}; if ({i}n == {k.p(2,3)}) break; {i}n++; end"
    if kind==1: b=f"for (int j = {w-1}; j >= 0; j -= {k.p(2,3)}) begin if (!{i}a[j]) begin {i}n += 1; continue; end {i}y ^= {i}a >> j; if ({k.bit()} && j < {w//2}) break; end"
    if kind==2: b=f"begin int j; j = 0; while (j < {w} && !{i}a[j]) j++; {i}n = {W}'(j); if (j < {w}) {i}y[j] = 1; end"
    if kind==3: b=f"begin int j; j = {k.r.randrange(4)}; do begin {i}y = {{{i}y[{w-2}:0], {i}a[j]}}; if ({i}y[1:0] == 2'b{k.p('10','11')}) break; j += 3; end while (j < {w}); {i}n = j; end"
    if kind==4: b=f"for (int p = 0; p < {w//4}; p++) begin : outer for (int q = 0; q < 4; q++) begin if ({i}a[p*4+q]) begin {i}n = {W}'(p*4+q); break; end {i}y[p*4+q] = {k.bit()}; end if ({i}n[1]) continue; {i}y[p*4 +: 4] = {i}y[p*4 +: 4] + {i}a[p*4 +: 4]; end"
    if kind==5: b=f"repeat ({k.p(3,5,w)}) begin {i}y = ({i}y << 1) | {w}'(^({i}y & {i}a)); if ({i}y == {i}a) {i}n = {i}n + 1'b1; end"
    c=k.ck(); clk=k.r.random()<.3
    k.body.append(f"""logic [{w-1}:0] {i}a, {i}y; logic [{W-1}:0] {i}n; assign {i}a = {k.V(w)}; {f'logic [{w-1}:0] {i}Y; logic [{W-1}:0] {i}N; always_ff @({k.edge(c)}) begin logic [{w-1}:0] {i}y; logic [{W-1}:0] {i}n; ' if clk else 'always_comb begin '}{i}n = '0; {i}y = {k.p("'0",i+'a',k.V(w))}; {b} {f'{i}Y <= {i}y; {i}N <= {i}n; ' if clk else ''}end""".replace(f"{i}a, {i}y; logic [{W-1}:0] {i}n;",f"{i}a;" if clk else f"{i}a, {i}y; logic [{W-1}:0] {i}n;",1))
    u=(i+"Y",i+"N") if clk else (i+"y",i+"n"); k.add(u[0],w); k.add(u[1],W)
def early(k):
    i=k.id("ea"); w=k.p(6,8,11); st=k.p("automatic ","automatic ","")
    k.body.append(f"""function {st}logic signed [{w-1}:0] {i}f(input logic signed [{w-1}:0] x, input logic [2:0] m = 3'd{k.r.randrange(8)}, input logic z = 1'b1); if (x == 0) return {k.p("'0","-1",str(k.r.randrange(30)))}; for (int j = 0; j < {w}; j++) begin if (m == 0) return x >>> j; if (x[j] ^ z) begin {i}f = x + {w}'(j); return {k.p(f'{i}f - m',f'{i}f',f'{w}\'({i}f / 3)')}; end m--; end return ~x; endfunction
task {st}{i}t(input logic [{w-1}:0] x, output logic [{w-1}:0] lo, hi, input int sh = 1); lo = x; hi = '0; if (x[0]) begin hi = x << sh; return; end while (sh > 0) begin lo = lo >> 1; sh--; if (lo[0]) break; end hi[{w-1} -: 2] = {{x[1], sh[0]}}; endtask
wire signed [{w-1}:0] {i}y = {i}f({k.V(w)}{k.p('',', '+k.V(3), f', .z({k.bit()})')}); logic [{w-1}:0] {i}l, {i}h; always_comb {i}t({k.V(w)}, {i}l, {i}h{k.p('',', 2',f', .sh({k.r.randrange(5)})')});""")
    k.add(i+"y",w,True); k.add(i+"l",w); k.add(i+"h",w)
def enums(k):
    i=k.id("en"); c=k.ck(); v=k.p("{A{0}, B{0}, C{0}, D{0}}","{A{0} = 1, B{0} = 2, C{0} = 4, D{0} = 8}","{A{0} = 3, B{0}, C{0} = 7, D{0} = 9}","{A{0}[2] = 2, C{0} = 5, D{0}}").replace("{0}",i)
    f="A"+i+("0" if "[2]" in v else ""); l="D"+i
    k.body.append(f"""typedef enum logic [3:0] {v} {i}e; {i}e {i}s, {i}n; logic {i}b; always_ff @(posedge {c} or posedge rst) if (rst) {i}s <= {f}; else {i}s <= {i}n;
always_comb begin {i}n = {i}s; {k.p(f'if ({k.bit()}) {i}n = {i}s.next();', f'if ({k.bit()}) {i}n = {i}s.prev(); else if ({k.bit()}) {i}n = {i}s.last();', f'if ({k.bit()}) {i}n = {i}e\'({i}s.first() + {i}s.num()); else if ({i}s == {l}) {i}n = {i}s.first; ', f'case ({i}s) {f}: if ({k.bit()}) {i}n = {l}; {l}: {i}n = {i}e\'({k.V(4)}); default: {i}n = {i}s.next(1); endcase')} {i}b = {i}s inside {{{f}, {l}}}; end wire [3:0] {i}v = {i}s; wire [3:0] {i}w = {i}n;""")
    k.add(i+"v",4); k.add(i+"w",4); k.B.append(i+"b")
def strs(k):
    i=k.id("st"); m=k.p("FAST","SLOW","TINY"); w=k.p(4,8,9)
    k.pre.append(f"""module m_{i} #(parameter string MODE = "FAST", parameter int W = 8, parameter logic [W-1:0] INIT = {{W{{1'b1}}}}, parameter type T = logic [W-1:0], parameter bit [2:0][3:0] TAB = {{4'h{k.p('a','3')}, 4'd{k.p(5,9)}, 4'b1010}}) (input clk, input T d, input logic e {k.p("= 1'b1","")}, output T q, output logic [7:0] n);
 localparam int L = $clog2(W) + 1; localparam logic [31:0] CH = {{MODE == "FAST" ? 8'd70 : 8'd{k.r.randrange(256)}, 24'({k.p('W * 3','$bits(T)','$bits(TAB)','TAB[1] * L')})}}; if (MODE == "FAST") begin : g always_ff @(posedge clk) if (e) q <= d ^ T'(INIT); end else if (MODE == "SLOW") begin : g T s [L]; always_ff @(posedge clk) begin s[0] <= d; for (int j = 1; j < $size(s); j++) s[j] <= s[j-1]; if (e) q <= s[$high(s)]; end end else begin : g case (W) 4, 5: assign q = d + TAB[W-3]; default: assign q = {{<<{{d}}}}; endcase end
 assign n = CH[31:24] ^ CH[7:0] ^ 8'(TAB[{k.p(0,1,2)}]); endmodule""")
    k.body.append(f"""wire [{w-1}:0] {i}q; wire [7:0] {i}n; m_{i} #(.MODE("{m}"), .W({w}){k.p('',f", .INIT({w}'d{k.r.randrange(1<<w)})",", .TAB('{1, 2, 3})")}) u_{i}(.clk({k.ck()}), .d({k.V(w)}), .e({k.bit()}), .q({i}q), .n({i}n));""")
    k.add(i+"q",w); k.add(i+"n",8)
def stat(k):
    i=k.id("sv"); c=k.ck(); w=k.p(5,8)
    k.body.append(f"""logic [{w-1}:0] {i}y, {i}z; always_ff @({k.edge(c)}) begin : {i}blk static logic [{w-1}:0] cnt = {k.r.randrange(1<<w)}; automatic logic [{w-1}:0] t = cnt; {k.p(f'if ({k.bit()}) cnt++;', f'cnt += {k.V(w)};', f'if ({k.bit()}) cnt = {k.V(w)}; else cnt = cnt - 1;')} {i}y <= {k.p('cnt','t','cnt ^ t')}; if ({k.bit()}) begin t = t * 3; {i}z <= t; end end""")
    k.add(i+"y",w); k.add(i+"z",w)
def ops(k):
    i=k.id("op"); w=k.p(6,8,16); sg=k.p("signed ","")
    L=[]
    for _ in range(k.p(2,3,4,5)):
        L.append(k.p(f"{i}x {k.p('+=','-=','^=','*=','<<=','>>=','>>>=','|=','&=')} {k.V(k.p(3,w))};", f"{i}x[{k.r.randrange(w)}] = {k.bit()};", f"{i}x[{k.V(2)[:0]}2'({k.E(3)}) +: 2] {k.p('=','+=','^=')} {k.V(2)};", f"{i}z = {i}x{k.p('++','--')};", f"{{{i}z[{w//2-1}:0], {i}x[{w-1}:{w//2}]}} = {k.V(w)};", f"if ({k.bit()}) {i}z = {i}x + {i}z; else {i}x = {i}z >>> 1;", f"{i}x = {w}'({i}z) {k.p('/','%')} {k.p('3','5','-2')};", f"{i}z = {i}x ** 2;", f"{i}z = {i}z {k.p('<<','>>','>>>')} {k.V(5)};", f"{i}x = -{i}x;", f"{i}x = ({i}z = {k.V(w)}) + 1;" if 0 else f"{i}z ^= {{{i}x[0], {i}x[{w-1}:1]}};"))
    c=k.ck(); sq=k.r.random()<.4
    k.body.append(f"logic {sg}[{w-1}:0] {i}x, {i}z; "+(f"always_ff @({k.edge(c)}{' or posedge rst' if k.rst else ''}) if (rst) begin {i}x = {k.r.randrange(32)}; {i}z = '1; end else begin " if sq else f"always_comb begin {i}x = {k.V(w)}; {i}z = {k.V(w)}; ")+" ".join(L)+" end")
    if sq: k.body.append(f"logic {sg}[{w-1}:0] {i}r; always_ff @({k.edge(c)}) {i}r <= {i}x ^ {i}z;"); k.outs += [(i+"x",w),(i+"z",w)]; k.add(i+"r",w,bool(sg))
    else: k.add(i+"x",w,bool(sg)); k.add(i+"z",w,bool(sg))
def strm(k):
    i=k.id("sm"); n=k.p(2,3,4)
    k.body.append(f"""typedef struct packed {{logic [15:0] len; logic [7:0] typ; logic [{n-1}:0][7:0] pay;}} {i}h; {i}h {i}a, {i}b; logic [{24+8*n-1}:0] {i}w; assign {i}w = {k.V(24+8*n)}; always_comb begin {k.p(f'{{>>{{{i}a.len, {i}a.typ, {i}a.pay}}}} = {i}w;', f'{i}a = {{<<8{{{i}w}}}};', f'{{<<8{{{i}a}}}} = {i}w;', f'{i}a = {i}h\'({{<<4{{{i}w}}}});')} {i}b = {i}a; {k.p(f'{i}b.pay = {{<<8{{{i}a.pay}}}};', f'{i}b.len = {{<<{{{i}a.len}}}};', f'{{{i}b.typ, {i}b.pay}} = {{<<{k.p(3,8,16)}{{{i}a.typ, {i}a.pay}}}};', f'foreach ({i}b.pay[j]) {i}b.pay[j] = {i}a.pay[$high({i}a.pay) - j] ^ {i}a.len[7:0];')} end wire [15:0] {i}l = {i}b.len; wire [{8*n-1}:0] {i}p = {i}b.pay;""")
    k.add(i+"l",16); k.add(i+"p",8*n)
def ifarr(k):
    i=k.id("ia"); n=k.p(2,3,4); w=k.p(4,8); c=k.ck()
    k.pre.append(f"""interface if_{i} #(parameter W = 4) (input logic c); logic [W-1:0] d; logic v, r; modport src(output d, v, input r); modport dst(input d, v, c, output r, import pick); function logic [W-1:0] pick(input logic [W-1:0] m); return v ? d & m : '0; endfunction endinterface
module s_{i} #(parameter int ID = 0, W = 4) (if_{i}.src o, input logic [W-1:0] x, input logic e); assign o.d = x + W'(ID); assign o.v = e {k.p('& o.r','')}; endmodule
module d_{i} #(parameter W = 4) (if_{i}.dst p [{n}], output logic [W-1:0] y); logic [W-1:0] q [{n}]; for (genvar g = 0; g < {n}; g++) begin : l always_ff @(posedge p[g].c) q[g] <= p[g].pick({w}'h{k.r.randrange(1<<w):x}) ^ q[g]; assign p[g].r = q[g][{k.r.randrange(w)}]; end always_comb begin y = '0; foreach (q[j]) y ^= {k.p('q[j]','(q[j] << j)','{q[j][0], q[j][W-1:1]}')}; end endmodule""".replace(" & o.r","") if 0 else f"""interface if_{i} #(parameter W = 4) (input logic c); logic [W-1:0] d; logic v, r; modport src(output d, v, input r); modport dst(input d, v, c, output r); endinterface
module s_{i} #(parameter int ID = 0, W = 4) (if_{i}.src o, input logic [W-1:0] x, input logic e); assign o.d = x + W'(ID); assign o.v = e; endmodule
module d_{i} #(parameter W = 4) (if_{i}.dst p [{n}], output logic [W-1:0] y); logic [W-1:0] q [{n}]; for (genvar g = 0; g < {n}; g++) begin : l always_ff @(posedge p[g].c) q[g] <= (p[g].v ? p[g].d : ~q[g]) ^ q[g]; assign p[g].r = q[g][{k.r.randrange(w)}]; end always_comb begin y = '0; foreach (q[j]) y ^= {k.p('q[j]','(q[j] << j)','{q[j][0], q[j][W-1:1]}')}; end endmodule""")
    k.body.append(f"""if_{i} #(.W({w})) {i}i [{n}] (.c({c})); wire [{n-1}:0] {i}r; for (genvar g = 0; g < {n}; g++) begin : {i}g s_{i} #(.ID(g * {k.p(1,3)}), .W({w})) s(.o({i}i[g]), .x({k.V(w)}), .e({k.bit()} ^ (g == 1))); assign {i}r[g] = {i}i[g].r; end wire [{w-1}:0] {i}y; d_{i} #({w}) u_{i}(.p({i}i), .y({i}y));""")
    k.add(i+"y",w); k.add(i+"r",n)
def cases(k):
    i=k.id("cs"); w=k.p(4,6); 
    def pat(): return f"{w}'b"+"".join(k.p("0","1","?") for _ in range(w))
    kw=k.p("casez","casez","casex","case_inside"); it=[pat() for _ in range(k.p(3,4,5))]
    if kw=="case_inside": it=[k.p(x,f"[{w}'d{(q:=k.r.randrange(1<<w-1))}:{w}'d{q+k.r.randrange(5)}]",x) for x in it]
    k.body.append(f"""logic [{w-1}:0] {i}s, {i}y; assign {i}s = {k.V(w)}; always_comb {k.p('','unique ' if 0 else '','priority ' if 0 else '')}{'case' if 'inside' in kw else kw} ({i}s) {'inside' if 'inside' in kw else ''} """+" ".join(f"{x}: {i}y = {k.V(w)};" for x in it)+f""" default: {i}y = {k.p("'x",k.V(w),"'0")}; endcase wire {i}m = {i}s ==? {pat()}; wire {i}o = {i}s inside {{{pat()}, {pat()}}};""")
    k.add(i+"y",w); k.B += [i+"m",i+"o"]; k.add(i+"m",1); k.add(i+"o",1)
def wide(k):
    i=k.id("wd"); w=k.p(66,96,129,200)
    k.body.append(f"""logic [{w-1}:0] {i}a, {i}b, {i}y; assign {i}a = {{{k.p(5,9,13)}{{{16}'({k.E(16)})}}}}; assign {i}b = {{{16}'({k.E(16)}), {k.p(48,64,30)}'d{k.r.randrange(1<<30)}, 16'({k.E(16)})}}; always_comb case (2'({k.E(2)})) 0: {i}y = {i}a {k.p('+','-','*')} {i}b; 1: {i}y = {i}a {k.p('/','%')} ({i}b | 1); 2: {i}y = $signed({i}a) {k.p('>>>','>>','<<')} {k.V(k.p(4,8))}; default: {i}y = {k.p(f'({i}a < {i}b) ? ~{i}a : -{i}b', f'{i}a ^ ({i}b << {w//2})', f'$signed({i}a) < $signed({i}b)', f"{w}'($signed({i}b[{w-3}:7]))", f'{i}a ** 3', f'$signed({i}a) / $signed({i}b | 3)')}; endcase
wire [15:0] {i}z = {i}y[{w-1} -: 16]; wire [15:0] {i}f = 16'($countones({i}y)) + {i}y[(7'({k.E(6)}) % {w-16}) +: 16]; wire {i}q = {k.p(f'^{i}y',f'|{i}y[{w-1}:40]',f'{i}y > {i}a',f'$signed({i}y) >= 0', f'$onehot0({i}y)')};""")
    k.add(i+"y",w); k.add(i+"z",16); k.add(i+"f",16); k.B.append(i+"q"); k.add(i+"q",1)
def nest(k):
    i=k.id("ns"); c=k.ck(); n=k.p(2,3); m=k.p(2,4)
    k.body.append(f"""typedef struct packed {{logic signed [4:0] t; logic [{m-1}:0][2:0] v; union packed {{logic [5:0] w; struct packed {{logic [2:0] hi, lo;}} s;}} u;}} {i}t; typedef {i}t [{n-1}:0] {i}r; {i}r {i}x [2]; {i}r {i}c; wire [1:0] {i}j = {k.V(2)}; wire {i}k = {k.bit()};
always_ff @(posedge {c}{k.p(' or posedge rst','')}) if (rst) {k.p(f"{i}x <= '{{default: '0}};", f"begin {i}x[0] <= '0; {i}x[1] <= '1; end", f"for (int q = 0; q < 2; q++) foreach ({i}x[,z]) {i}x[q][z] <= '{{t: -3, v: '1, u: 6'(q)}};" if 0 else f"for (int q = 0; q < 2; q++) for (int z = 0; z < {n}; z++) {i}x[q][z] <= '{{t: -3, v: '1, u: 6'(q)}};")} else begin if ({k.bit()}) {i}x[{i}k][{i}j % {n}].v[{i}j & {m-1}] <= {k.V(3)}; if ({k.bit()}) {i}x[!{i}k][{k.r.randrange(n)}].u.s.{k.p('hi','lo')} <= {k.V(3)}; if ({k.bit()}) {i}x[{i}k][{k.r.randrange(n)}].t <= {i}x[0][0].t {k.p('+','-','*','>>>')} {k.V(3)}; {k.p('',f'if ({k.bit()}) {i}x[1] <= {i}x[0];')} end
always_comb begin {i}c = {i}x[{k.bit()}]; {i}c[0].u.w = {i}c[{n-1}].u.w ^ 6'({i}c[0].t); if ({i}c[1].t < 0) {i}c[1].v = {{<<3{{{i}c[1].v}}}}; end wire signed [4:0] {i}a = {i}c[{i}j % {n}].t; wire [{3*m-1}:0] {i}b = {i}c[1].v; wire [5:0] {i}d = {i}c[0].u;""")
    k.add(i+"a",5,True); k.add(i+"b",3*m); k.add(i+"d",6)
def inexp(k):
    i=k.id("ix"); w=k.p(4,8); c=k.ck()
    k.body.append(f"""logic [{w-1}:0] {i}p, {i}q; logic [{w-1}:0] {i}m [4]; always_ff @(posedge {c}) begin logic [2:0] j; logic [{w-1}:0] t; j = 3'({k.E(3)}); {k.p(f'if ((t = {k.V(w)}) > {k.r.randrange(1<<w)}) {i}p <= t;', f't = {i}p; if ({k.bit()}) begin {i}m[j++ & 3] = t; {i}m[j & 3] = {k.V(w)}; end {i}p <= {k.V(w)};', f't = {k.V(w)}; {i}p <= t++; if (j[0]) {i}p <= --t;', f"t = 0; for (int z = 0; z < 4; z++) t += {i}m[z]; {i}m[j[1:0]] = {k.V(w)}; {i}p <= t;")} {i}q <= t ^ {w}'(j); end""")
    k.add(i+"p",w); k.add(i+"q",w)
def hier(k):
    i=k.id("hi"); w=k.p(4,8); c=k.ck()
    k.pre.append(f"""package q_{i}; parameter int W = {w}; typedef logic [W-1:0] w_t; function automatic w_t rot(w_t x, int n); for (int j = 0; j < n; j++) x = {{x[W-2:0], x[W-1]}}; return x; endfunction function automatic w_t mix(w_t x, w_t y); return rot(x, 1) ^ (y {k.p('+','-','&')} rot(y, {k.p(2,3)})); endfunction localparam w_t K [3] = '{{rot(1, 2), mix({k.p(3,5)}, 9), W'(-1)}}; localparam int unsigned D = $clog2(K[1] + 2); endpackage
module m_{i} import q_{i}::*; #(parameter int N = 2) (input logic clk, input w_t d, output w_t q, output logic [15:0] h); w_t s [N+1]; assign s[0] = d; genvar g; generate for (g = 0; g < N; g = g + 1) begin : st w_t r; if (g % 2) begin always_ff @(posedge clk) r <= mix(s[g], K[g % 3]); end else begin always_comb r = mix(K[g % 3], s[g]); end assign s[g+1] = r; end endgenerate assign q = s[N]; assign h = 16'(st[0].r) + (16'(st[N-1].r) << D); endmodule""")
    k.body.append(f"""wire [{w-1}:0] {i}q; wire [15:0] {i}h; m_{i} #(.N({k.p(1,2,3,4)})) u_{i}(.clk({c}), .d({k.V(w)}), .q({i}q), .h({i}h)); wire [{w-1}:0] {i}z = u_{i}.st[0].r ^ {w}'(q_{i}::D);""")
    k.add(i+"q",w); k.add(i+"h",16); k.add(i+"z",w)
ALL=[loops,loops,early,enums,strs,stat,ops,ops,strm,ifarr,cases,wide,nest,inexp,hier]
def make(name,r): return K(name,r).text(ALL)
