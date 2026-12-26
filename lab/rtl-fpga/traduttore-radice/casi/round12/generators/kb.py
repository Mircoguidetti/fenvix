"""control and storage of real chips: register banks behind an interface, skid buffers with a type parameter, asynchronous fifos, caches with PLRU, reorder buffers, interrupt controllers, latch register files, DMA descriptors, UART, arbiters"""
from kit import K
def regbank(k):
    i=k.id("rb"); n=k.p(4,8); c=k.ck(); syn=k.p("@(posedge clk)","@(posedge clk or negedge rn)")
    k.pre.append(f"""interface bus_{i} #(parameter int AW = 4, DW = 32) (input logic clk, input logic rn); logic sel, wr; logic [AW-1:0] ad; logic [DW/8-1:0] be; logic [DW-1:0] wd, rd; logic rdy; modport m(output sel, wr, ad, be, wd, input rd, rdy); modport s(input clk, rn, sel, wr, ad, be, wd, output rd, rdy);
 function automatic logic hit(logic [AW-1:0] x); return sel && ad == x; endfunction endinterface
package pk_{i}; typedef struct packed {{logic [7:0] ver; logic [{k.p(3,7)}:0] thr; logic irq_en; logic en;}} ctl_t; localparam ctl_t RST = '{{ver: 8'h{k.r.randrange(256):x}, en: 1'b1, default: '0}}; typedef enum logic [3:0] {{A_CTL, A_STAT={k.p(1,3)}, A_CNT=5, A_KEY='h{k.p('8','c')}}} ad_e; endpackage
module m_{i} import pk_{i}::*; (bus_{i}.s b, input logic [7:0] ev, output ctl_t ctl, output logic [31:0] cnt, output logic [7:0] stat); logic [31:0] key [{n}]; logic [31:0] mask; for (genvar g = 0; g < 4; g++) assign mask[8*g +: 8] = {{8{{b.be[g]}}}};
 always_ff {syn} if (!b.rn) begin ctl <= RST; cnt <= '0; stat <= '0; end else begin stat <= stat | ev; if (ctl.en) cnt <= cnt + 32'($countones(ev)); if (b.sel & b.wr) {k.p('unique ','')}case (b.ad)
  A_CTL: ctl <= {k.p('ctl_t\'((ctl & ~mask) | (b.wd & mask))', '$bits(ctl_t)\'((32\'(ctl) & ~mask) | (b.wd & mask))')}; A_STAT: stat <= (stat & ~(b.wd[7:0] & mask[7:0])) | ev; A_CNT: for (int j = 0; j < 4; j++) if (b.be[j]) cnt[j*8 +: 8] <= b.wd[j*8 +: 8]; default: ; endcase end
 always_ff @(posedge b.clk) if (b.sel && b.wr && b.ad >= A_KEY) for (int j = 0; j < 4; j++) if (b.be[j]) key[b.ad[{n.bit_length()-2}:0]][{k.p('j*8 +: 8','j*8+7 -: 8')}] <= b.wd[{k.p('j*8 +: 8','(3-j)*8 +: 8')}];
 always_comb begin b.rd = '0; b.rdy = 1'b1; case (b.ad) inside A_CTL: b.rd = 32'(ctl); A_STAT: b.rd[7:0] = stat; A_CNT: b.rd = cnt; [A_KEY:4'd15]: begin b.rd = key[b.ad[{n.bit_length()-2}:0]]; b.rdy = !b.wr; end default: b.rd = 32'hdead_beef; endcase end endmodule""")
    k.body.append(f"""bus_{i} #(.AW(4), .DW(32)) {i}b(.clk({c}), .rn(!rst)); assign {i}b.sel = {k.bit()}, {i}b.wr = {k.bit()}; assign {i}b.ad = {k.V(4)}; assign {i}b.be = {k.V(4)}; assign {i}b.wd = {k.V(32)}; pk_{i}::ctl_t {i}c; wire [31:0] {i}n, {i}r = {i}b.rd; wire [7:0] {i}s; m_{i} u_{i}(.b({i}b{k.p('','.s')}), .ev({k.V(8)}), .ctl({i}c), .cnt({i}n), .stat({i}s)); wire [7:0] {i}v = {i}c.ver; wire {i}h = {i}b.hit(4'd{k.p(0,5)}) & {i}b.rdy;""".replace("clk or negedge rn","b.clk or negedge b.rn"))
    k.pre[-1]=k.pre[-1].replace("always_ff @(posedge clk)","always_ff @(posedge b.clk)").replace("always_ff @(posedge clk or negedge rn)","always_ff @(posedge b.clk or negedge b.rn)")
    k.add(i+"n",32); k.add(i+"r",32); k.add(i+"s",8); k.add(i+"v",8); k.B.append(i+"h"); k.add(i+"h",1)
def skid(k):
    i=k.id("sk"); w=k.p(5,8,17); c=k.ck()
    k.pre.append(f"""module m_{i} #(parameter type T = logic [7:0], parameter bit OUTREG = 1) (input logic clk, rst, input T d, input logic v, output logic r, output T q, output logic qv, input logic qr);
 if (OUTREG) begin : o T s; logic sv; assign r = !sv; always_ff @(posedge clk{k.p(' or posedge rst','')}) if (rst) begin sv <= 0; qv <= 0; s <= T'(0); q <= T'('0); end else begin if (qr || !qv) begin qv <= sv | v; q <= sv ? s : d; sv <= 0; end else if (v && r) begin s <= d; sv <= 1; end end end
 else begin : c T m [2]; logic [1:0] n; logic p; assign r = n != 2; assign qv = |n; assign q = m[p]; always_ff @(posedge clk or posedge rst) if (rst) {{n, p}} <= '0; else begin if (v & r) m[p ^ n[0]] <= d; n <= n + 2'(v & r) - 2'(qv & qr); p <= p ^ (qv & qr); end end endmodule""")
    k.body.append(f"""typedef struct packed {{logic last; logic signed [{w-1}:0] d; logic [1:0] u;}} {i}t; {i}t {i}a, {i}q; logic {i}r, {i}v; assign {i}a = '{{last: {k.bit()}, d: {k.V(w)}, u: {k.V(2)}}}; m_{i} #(.T({i}t), .OUTREG({k.p(0,1)})) u_{i}(.clk({c}), .rst, .d({i}a), .v({k.bit()}), .r({i}r), .q({i}q), .qv({i}v), .qr({k.bit()}));
wire signed [{w-1}:0] {i}d = {i}q.d; wire {i}l = {i}q.last & {i}v;""")
    k.add(i+"d",w,True); k.add(i+"l",1); k.B += [i+"l",i+"r"]
def afifo(k):
    i=k.id("af"); a=k.p(2,3); w=k.p(4,8,33); wc,rc=k.ck(),k.ck(); ft=k.p(0,1)
    k.pre.append(f"""module m_{i} #(parameter W = 8, A = 2, parameter bit FT = 0) (input wc, rc, rst, we, re, input [W-1:0] d, output logic [W-1:0] q, output logic full, empty);
 logic [W-1:0] m [1<<A]; logic [A:0] wb, wg, rb, rg; (* async_reg = "true" *) logic [A:0] wq [2], rq [2]; function automatic [A:0] gray(input [A:0] x); gray = x ^ (x >> 1); endfunction function automatic [A:0] bin(input [A:0] g); for (int j = 0; j <= A; j++) bin[j] = ^(g >> j); endfunction
 wire [A:0] wn = wb + (A+1)'(we & ~full), rn = rb + (A+1)'(re & ~empty); always_ff @(posedge wc or posedge rst) if (rst) {{wb, wg, full}} <= 0; else begin wb <= wn; wg <= gray(wn); full <= gray(wn) == {{~rq[1][A:A-1], rq[1][A-2:0]}}; end always_ff @(posedge wc) if (we && !full) m[wb[A-1:0]] <= d;
 always_ff @(posedge rc or posedge rst) if (rst) begin {{rb, rg}} <= '0; empty <= 1; end else begin {{rb, rg}} <= {{rn, gray(rn)}}; empty <= gray(rn) == wq[1]; end always_ff @(posedge wc or posedge rst) if (rst) rq <= '{{default: '0}}; else begin rq[1] <= rq[0]; rq[0] <= rg; end
 always_ff @(posedge rc or posedge rst) if (rst) begin wq[0] <= 0; wq[1] <= 0; end else {k.p('{wq[1], wq[0]} <= {wq[0], wg};','begin wq[0] <= wg; wq[1] <= wq[0]; end')} if (FT) begin assign q = m[rb[A-1:0]]; end else always_ff @(posedge rc) if (re & !empty) q <= m[rb[A-1:0]]; wire [A:0] lvl = bin(wg) - bin(rq[1]); endmodule""".replace("[A-2:0]","[A-2:0]"))
    k.body.append(f"wire [{w-1}:0] {i}q; wire {i}f, {i}e; m_{i} #({w}, {a}, {ft}) u_{i}({wc}, {rc}, rst, {k.bit()}, {k.bit()}, {k.V(w)}, {i}q, {i}f, {i}e); wire [{a}:0] {i}l = u_{i}.lvl;")
    k.add(i+"q",w); k.add(i+"l",a+1); k.B += [i+"f",i+"e"]
def cache(k):
    i=k.id("ca"); ways=k.p(2,4); sets=k.p(4,8); sb=sets.bit_length()-1; tb=k.p(3,5); lw=k.p(32,64,128); wb=ways.bit_length()-1; bw=lw//8; c=k.ck()
    k.body.append(f"""logic [{ways-1}:0][{tb-1}:0] {i}tag [{sets}]; logic [{ways-1}:0] {i}val [{sets}]; logic [{lw-1}:0] {i}dat [{ways}][{sets}]; logic [{ways-2}:0] {i}pl [{sets}]; logic [{ways-1}:0] {i}h; logic [{wb-1}:0] {i}hw, {i}vw; logic [{sb-1}:0] {i}s; logic [{tb-1}:0] {i}t; logic [{lw-1}:0] {i}q; logic {i}we; logic [{bw-1}:0] {i}be; logic [{lw-1}:0] {i}d;
assign {i}s = {k.V(sb)}; assign {i}t = {k.V(tb)}; assign {i}we = {k.bit()}; assign {i}be = {k.V(bw)}; assign {i}d = {k.V(lw)}; wire {i}hit = |{i}h;
always_comb begin {i}hw = '0; for (int w = 0; w < {ways}; w++) begin {i}h[w] = {i}val[{i}s][w] && ({i}tag[{i}s][w] == {i}t); if ({i}h[w]) {i}hw |= {wb}'(w); end {i}vw = {'{'+i+'pl['+i+'s][0], '+i+'pl['+i+'s][0] ? '+i+'pl['+i+'s][2] : '+i+'pl['+i+'s][1]}' if ways==4 else i+'pl['+i+'s]'}; {k.p(f"for (int w = 0; w < {ways}; w++) if (!{i}val[{i}s][w]) begin {i}vw = {wb}'(w); break; end",'')} end
always_ff @(posedge {c} or posedge rst) if (rst) for (int j = 0; j < {sets}; j++) begin {i}val[j] <= '0; {i}pl[j] <= '0; end else if ({k.bit()}) begin automatic logic [{wb-1}:0] w = {i}hit ? {i}hw : {i}vw; if (!{i}hit) begin {i}val[{i}s][w] <= 1'b1; {i}tag[{i}s][w] <= {i}t; end {f"{i}pl[{i}s][0] <= !w[1]; if (w[1]) {i}pl[{i}s][2] <= !w[0]; else {i}pl[{i}s][1] <= ~w[0];" if ways==4 else f"{i}pl[{i}s] <= ~w;"} end
for (genvar w = 0; w < {ways}; w++) begin : {i}g always_ff @(posedge {c}) if ({i}we && {i}hw == w) for (int b = 0; b < {bw}; b++) if ({i}be[b]) {i}dat[w][{i}s][b*8 +: 8] <= {i}d[b*8 +: 8]; end
always_ff @({k.edge(k.ck())}) if ({k.bit()}) {i}q <= {i}dat[{i}hw][{i}s]; wire [7:0] {i}y = {i}q[{{{k.V(lw//8).join(['3','']) [:0]}{(bw.bit_length()-1)}'({k.E(4)}), 3'b000}} +: 8];""")
    k.add(i+"hw",wb); k.add(i+"y",8); k.add(i+"vw",wb); k.B.append(i+"hit"); k.add(i+"q",lw)
def rob(k):
    i=k.id("ro"); n=k.p(4,6,8); b=(n-1).bit_length(); c=k.ck()
    k.body.append(f"""typedef struct packed {{logic v, done; logic [4:0] rd; union packed {{logic [15:0] d; logic [1:0][7:0] h;}} u;}} {i}t; {i}t [{n-1}:0] {i}q; logic [{b-1}:0] {i}h, {i}w; logic [15:0] {i}o; logic {i}ov;
always_ff @(posedge {c}{k.p(' or posedge rst','')}) if (rst) begin foreach ({i}q[j]) {i}q[j].v <= 1'b0; {i}h <= '0; {i}w <= '0; {i}ov <= 0; end else begin {i}ov <= 1'b0; if ({k.bit()} && !{i}q[{i}w].v) begin {i}q[{i}w] <= '{{v: 1'b1, done: 1'b0, rd: {k.V(5)}, u: 16'({k.E(16)})}}; {i}w <= {i}w == {n-1} ? '0 : {i}w + 1'b1; end
 for (int j = 0; j < {n}; j++) if ({i}q[j].v && !{i}q[j].done && {i}q[j].rd[{b-1}:0] == {b}'({k.E(4)})) begin {i}q[j].done <= 1; {i}q[j].u.{k.p('d <= '+k.V(16),'h[1] <= '+k.V(8), 'h['+k.bit()+'] <= '+k.V(8))}; end
 if ({i}q[{i}h].v && {i}q[{i}h].done) begin {i}ov <= 1; {i}o <= {i}q[{i}h].u.d; {i}q[{i}h].v <= 0; {i}h <= ({i}h == {n-1}) ? 0 : {i}h + 1; end if ({k.bit()} && {k.bit()}) for (int j = 0; j < {n}; j++) {i}q[j].v <= 0; end
logic [{n-1}:0] {i}p; always_comb for (int j = 0; j < {n}; j++) {i}p[j] = {i}q[j].v & ~{i}q[j].done;""")
    k.add(i+"o",16); k.add(i+"p",n); k.add(i+"w",b); k.B.append(i+"ov")
def arb(k):
    i=k.id("ar"); n=k.p(4,5,8); c=k.ck(); b=(n-1).bit_length()
    f=k.p(f"""always_comb begin {i}g = '0; for (int j = 0; j < {n}; j++) begin automatic int x = (int'({i}l) + 1 + j) % {n}; if ({i}r[x]) begin {i}g[x] = 1'b1; break; end end end""",
     f"""wire [{2*n-1}:0] {i}dr = {{{i}r, {i}r}}, {i}dg = {i}dr & ~({i}dr - {2*n}'({n}'(1) << {i}l)); assign {i}g = {i}dg[{n-1}:0] | {i}dg[{2*n-1}:{n}];""",
     f"""logic [{n-1}:0] {i}mk; assign {i}mk = {i}r & ~(({n}'(2) << {i}l) - 1'b1); assign {i}g = |{i}mk ? {i}mk & -{i}mk : {i}r & (~{i}r + 1'b1);""")
    k.body.append(f"""logic [{n-1}:0] {i}r, {i}g; logic [{b-1}:0] {i}l, {i}x; assign {i}r = {k.V(n)}; {f}
always_comb begin {i}x = '0; for (int j = 0; j < {n}; j++) if ({i}g[j]) {i}x |= j[{b-1}:0]; end always_ff @(posedge {c} or posedge rst) if (rst) {i}l <= {b}'({n-1}); else if (|{i}g && {k.bit()}) {i}l <= {i}x;""")
    k.add(i+"g",n); k.add(i+"x",b); k.add(i+"l",b)
def irq(k):
    i=k.id("ir"); n=k.p(6,8); c=k.ck(); pw=k.p(2,3)
    k.body.append(f"""logic [{n-1}:0] {i}pd, {i}en; logic [{n-1}:0][{pw-1}:0] {i}pr; logic [{pw-1}:0] {i}th, {i}mx; logic [$clog2({n}+1)-1:0] {i}id; wire {i}cl = {k.bit()};
always_ff @(posedge {c} or posedge rst) if (rst) begin {i}pd <= 0; {i}en <= '1; {i}pr <= {k.p("'0","'1","{%d{%d'd1}}"%(n,pw))}; {i}th <= 0; end else begin for (int j = 0; j < {n}; j++) begin if ({i}cl && {i}id == j + 1) {i}pd[j] <= 1'b0; else {i}pd[j] <= {i}pd[j] | (({k.V(n)}) >> j); end if ({k.bit()}) {i}pr[{k.V(3)[:0]}3'({k.E(3)})%{n}] <= {k.V(pw)}; if ({k.bit()}) {{{i}en, {i}th}} <= {k.V(n+pw)}; end
always_comb begin {i}mx = {i}th; {i}id = 0; for (int j = {n-1}; j >= 0; j--) if ({i}pd[j] && {i}en[j] && {i}pr[j] {k.p('>=','>')} {i}mx) begin {i}mx = {i}pr[j]; {i}id = j + 1; end end""")
    k.add(i+"id",n.bit_length()); k.add(i+"mx",pw); k.add(i+"pd",n)
def latrf(k):
    i=k.id("lr"); n=k.p(2,4); w=k.p(4,8); c=k.ck(); b=n.bit_length()-1
    k.body.append(f"""logic [{w-1}:0] {i}m [{n}]; logic [{w-1}:0] {i}d; logic [{n-1}:0] {i}we, {i}cg; logic [{b-1}:0] {i}a; assign {i}a = {k.V(b)}; always_ff @(posedge {c}) {i}d <= {k.V(w)}; for (genvar g = 0; g < {n}; g++) begin : {i}g logic en_l; always_latch if (!{c}) en_l = {k.bit()} && {i}a == g; wire gck = {c} & en_l; always_latch if (gck) {i}m[g] = {i}d; assign {i}cg[g] = en_l; end
wire [{w-1}:0] {i}q = {i}m[{k.V(b)[:0]}{b}'({k.E(4)})];""")
    k.add(i+"q",w); k.add(i+"d",w); k.add(i+"cg",n)
def dma(k):
    i=k.id("dm"); n=k.p(2,4); b=n.bit_length()-1; c=k.ck()
    k.body.append(f"""typedef struct packed {{logic [15:0] src; logic [7:0] len; logic [1:0] sz; logic irq, vld;}} {i}t; {i}t {i}ds [{n}]; {i}t {i}cu; logic [{b-1}:0] {i}ix; enum logic [1:0] {{{i}F, {i}X, {i}W}} {i}st; logic [15:0] {i}ad;
always_ff @(posedge {c}) begin if ({k.bit()}) begin case (2'({k.E(4)})) 0: {i}ds[{b}'({k.E(4)})].src <= {k.V(16)}; 1: {i}ds[{b}'({k.E(4)})].len <= {k.V(8)}; 2: {{{i}ds[{b}'({k.E(4)})].sz, {i}ds[{b}'({k.E(4)})].irq}} <= {k.V(3)}; default: {i}ds[{b}'({k.E(4)})].vld <= 1; endcase end
 if (rst) begin {i}st <= {i}F; {i}ix <= '0; end else unique case ({i}st) {i}F: begin {i}cu <= {i}ds[{i}ix]; if ({i}ds[{i}ix].vld) {i}st <= {i}X; else {i}ix <= {i}ix + 1; end {i}X: begin {i}ad <= {i}cu.src; {i}cu.src <= {i}cu.src + (16'd1 << {i}cu.sz); {i}cu.len <= {i}cu.len - 1'b1; if ({i}cu.len <= 1) {i}st <= {i}W; end {i}W: begin {i}ds[{i}ix].vld <= 1'b0; {i}st <= {i}F; {i}ix <= {i}ix + 1'b1; end endcase end wire {i}dn = {i}st == {i}W && {i}cu.irq;""")
    k.add(i+"ad",16); k.add(i+"ix",b); k.B.append(i+"dn"); k.add(i+"dn",1)
def uart(k):
    i=k.id("ua"); dv=k.p(1,2,3); c=k.ck(); par=k.p(0,1)
    k.body.append(f"""logic [{9+par}:0] {i}sh = '1; logic [3:0] {i}n; logic [1:0] {i}dv; wire {i}tx = {i}sh[0]; logic [7:0] {i}rx; logic [{8+par}:0] {i}rs; logic [3:0] {i}rn; logic [1:0] {i}rd; logic {i}ok, {i}rq;
wire [7:0] {i}d = {k.V(8)}; always_ff @(posedge {c} or posedge rst) if (rst) begin {i}n <= 0; {i}dv <= 0; {i}sh <= '1; end else if ({i}n == 0) begin if ({k.bit()}) begin {i}sh <= {{1'b1, {'^'+i+'d, ' if par else ''}{i}d, 1'b0}}; {i}n <= {10+par}; {i}dv <= {dv}; end end else if ({i}dv != 0) {i}dv <= {i}dv - 1; else begin {i}dv <= {dv}; {i}sh <= {{1'b1, {i}sh[$left({i}sh):1]}}; {i}n <= {i}n - 1'd1; end
always_ff @({k.p('posedge','negedge')} {c}) begin {i}rq <= {i}tx; {i}ok <= 0; if (rst) begin {i}rn <= 0; {i}rd <= 0; end else if ({i}rn == 0) begin if (!{i}tx && {i}rq) begin {i}rn <= {9+par}; {i}rd <= {dv}; end end else if (|{i}rd) {i}rd <= {i}rd - 1; else begin {i}rd <= {dv}; {i}rs <= {{{i}tx, {i}rs[{8+par}:1]}}; {i}rn <= {i}rn - 1; if ({i}rn == 1) begin {i}rx <= {i}rs[{8+par}:{1+par}]; {i}ok <= {'~^'+i+'rs' if par else i+'tx'}; end end end""")
    k.add(i+"rx",8); k.B += [i+"ok",i+"tx"]; k.add(i+"tx",1)
def bwmem(k):
    i=k.id("bm"); w=k.p(8,32,72); n=k.p(4,8,16); b=n.bit_length()-1; c,c2=k.ck(),k.ck(); g=k.p(1,4,8); L=w//g
    k.body.append(f"""logic [{L-1}:0][{g-1}:0] {i}m [{n-1}:0]; logic [{b-1}:0] {i}a, {i}b; logic [{w-1}:0] {i}q, {i}r; logic [{L-1}:0] {i}s; assign {i}a = {k.V(b)}; assign {i}b = {k.V(b)}; assign {i}s = {k.V(L)}; wire [{L-1}:0][{g-1}:0] {i}d = {k.V(w)};
always_ff @(posedge {c}) if ({k.bit()}) begin {k.p(f"for (int j = 0; j < {L}; j++) if ({i}s[j]) {i}m[{i}a][j] <= {i}d[j];", f"foreach ({i}s[j]) {i}m[{i}a][j] <= {i}s[j] ? {i}d[{L-1}-j] : {i}m[{i}a][j];")} {i}q <= {k.p(f'{i}m[{i}a]', f'{i}m[{i}a] ^ {i}d')}; end
always_ff @({k.edge(c2)}) begin {i}r <= {i}m[{i}b]; {f"if ({i}a == {i}b) {i}r <= {i}d;" if k.r.random()<.4 else ''} end""")
    k.add(i+"q",w); k.add(i+"r",w)
def gen(k):
    i=k.id("cg"); c=k.ck(); 
    x=k.p(f"logic {i}l; always_latch if (!{c}) {i}l <= {k.bit()}; wire {i}c = {c} & {i}l;", f"logic {i}c = 0; always_ff @(posedge {c}) if ({k.bit()}) {i}c <= ~{i}c;", f"logic [2:0] {i}n = 0; always_ff @(posedge {c}) {i}n <= {i}n + 1; wire {i}c = {i}n[{k.p(0,1,2)}];", f"wire {i}c = ~{c};",
      f"logic {i}l; always_ff @(negedge {c}) {i}l <= {k.bit()}; logic {i}c; always_comb {i}c = {i}l && {c};", f"logic [1:0] {i}k; always_ff @(negedge {c}) {i}k <= {k.V(2)}; wire {i}c = {i}k[0] ? {c} : ({i}k[1] & {k.ck()});")
    k.body.append(x); k.cks.append(i+"c"); k.per[i+"c"]=None
    w=k.p(4,8); k.body.append(f"logic [{w-1}:0] {i}r; always_ff @(posedge {i}c{' or posedge rst' if k.rst else ''}) if (rst) {i}r <= {k.p(0,3)}; else {i}r <= {k.V(w)};"); k.add(i+"r",w)
ALL=[regbank,skid,afifo,cache,rob,arb,irq,latrf,dma,uart,bwmem,bwmem,gen,gen]
def make(name,r): return K(name,r).text(ALL)
