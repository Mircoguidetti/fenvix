//T xbar
//T csr
//T cam
//T cache
//T rob
//T systolic
//T noc
//T lsq
//T barrel512
//T divpipe
//T tcam
//T plic
//T bpred
//T scoreboard
module xbar #(N=16,M=16,W=32)(input logic clk, rst_n, input logic [N-1:0] v, input logic [N-1:0][3:0] d, input logic [N-1:0][W-1:0] x, output logic [N-1:0] r, output logic [M-1:0] ov, input logic [M-1:0] ordy, output logic [M-1:0][W-1:0] o);
 logic [M-1:0][N-1:0] req, gnt; logic [M-1:0][$clog2(N)-1:0] ptr;
 always_comb begin req = '0; for (int i=0;i<N;i++) if (v[i]) req[d[i]][i] = 1'b1; end
 always_comb begin gnt = '0; for (int m=0;m<M;m++) for (int k=0;k<N;k++) begin automatic logic [3:0] j; j = ptr[m] + 4'(k); if (gnt[m] == 0 && req[m][j]) gnt[m][j] = 1'b1; end end
 always_comb begin r = '0; for (int m=0;m<M;m++) r |= gnt[m] & {N{ordy[m] | ~ov[m]}}; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ov <= '0; ptr <= '0; o <= '0; end else for (int m=0;m<M;m++) if (ordy[m] | ~ov[m]) begin ov[m] <= |gnt[m]; for (int i=0;i<N;i++) if (gnt[m][i]) begin o[m] <= x[i]; ptr[m] <= 4'(i+1); end end
endmodule
module csr (input logic clk, rst_n, we, input logic [11:0] a, input logic [31:0] wd, output logic [31:0] rd, output logic irq, input logic [15:0] ev);
 logic [31:0] scr, epc, cause, tval, tvec, st, ie; logic [63:0] cyc, ins; logic [63:0] hpm [3:31]; logic [31:0] evt [3:31]; logic [7:0] pcfg [16]; logic [31:0] paddr [16];
 always_comb begin rd = '0; unique case (a) inside 12'h300: rd = st; 12'h304: rd = ie; 12'h305: rd = tvec; 12'h340: rd = scr; 12'h341: rd = epc; 12'h342: rd = cause; 12'h343: rd = tval; 12'hb00: rd = cyc[31:0]; 12'hb80: rd = cyc[63:32]; 12'hb02: rd = ins[31:0]; 12'hb82: rd = ins[63:32]; [12'hb03:12'hb1f]: rd = hpm[a[4:0]][31:0]; [12'hb83:12'hb9f]: rd = hpm[a[4:0]][63:32]; [12'h323:12'h33f]: rd = evt[a[4:0]]; [12'h3a0:12'h3a3]: for (int i=0;i<4;i++) rd[8*i+:8] = pcfg[{a[1:0],2'(i)}]; [12'h3b0:12'h3bf]: rd = paddr[a[3:0]]; default:; endcase end
 for (genvar i=3;i<32;i++) begin : H always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin hpm[i] <= 0; evt[i] <= 0; end else begin if (we && a == 12'h320+i) evt[i] <= wd; if (we && a == 12'hb00+i) hpm[i][31:0] <= wd; else if (we && a == 12'hb80+i) hpm[i][63:32] <= wd; else hpm[i] <= hpm[i] + |(evt[i][15:0] & ev); end end
 for (genvar i=0;i<16;i++) begin : P always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin pcfg[i] <= 0; paddr[i] <= 0; end else if (!pcfg[i][7]) begin if (we && a == 12'h3a0+i/4) pcfg[i] <= wd[8*(i%4)+:8] & 8'h9f; if (we && a==12'h3b0+i && !(i<15 && pcfg[(i+1)%16][7] && pcfg[(i+1)%16][4:3]==1)) paddr[i] <= wd; end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin {scr,epc,cause,tval,tvec,st,ie} <= '0; cyc <= 0; ins <= 0; end else begin cyc <= cyc+1; ins <= ins + ev[0]; if (we) case (a) 12'h300: st <= wd & 32'h1888; 12'h304: ie <= wd; 12'h305: tvec <= {wd[31:2],1'b0,wd[0]}; 12'h340: scr<=wd; 12'h341: epc <= {wd[31:1],1'b0}; 12'h342: cause <= wd; 12'h343: tval <= wd; endcase end
 assign irq = st[3] & |(ie[15:0] & ev);
endmodule
module cam #(N=64,K=24,V=16)(input logic clk, rst, ins, del, input logic [K-1:0] k, sk, input logic [V-1:0] v, output logic hit, output logic [V-1:0] q, output logic [$clog2(N)-1:0] hidx, output logic full);
 typedef struct packed {logic vld; logic [K-1:0] key; logic [V-1:0] val;} e_t; e_t [N-1:0] t; logic [N-1:0] m, vv; logic [$clog2(N)-1:0] fr;
 always_comb begin for (int i=0;i<N;i++) begin m[i] = t[i].vld && t[i].key == sk; vv[i] = t[i].vld; end hit = |m; full = &vv; q = '0; hidx = '0; fr = '0; for (int i=0;i<N;i++) if (m[i]) begin q |= t[i].val; hidx |= i; end for (int i=N-1;i>=0;i--) if (!vv[i]) fr = i; end
 always_ff @(posedge clk) if (rst) t <= '0; else begin if (ins && !full) t[fr] <= '{1'b1,k,v}; if (del && hit) t[hidx].vld <= 1'b0; end
endmodule
module cache #(S=64,WY=4)(input logic clk, rst_n, req, we, input logic [31:0] a, wd, input logic [3:0] be, output logic [31:0] rd, output logic hit, busy, output logic mreq, output logic [31:0] ma, input logic mack, input logic [127:0] md);
 logic [127:0] data [WY][S]; logic [21:0] tag [WY][S]; logic [S-1:0] vld [WY]; logic [2:0] lru [S]; logic [WY-1:0] h; logic [1:0] hw, vw; wire [5:0] ix = a[9:4]; logic [127:0] ln;
 for (genvar w=0;w<WY;w++) assign h[w] = vld[w][ix] && tag[w][ix] == a[31:10];
 always_comb begin hw = {h[3]|h[2],h[3]|h[1]}; hit = |h; ln = data[hw][ix]; rd = ln[a[3:2]*32+:32]; vw = lru[ix][0] ? {1'b0, ~lru[ix][1]} : {1'b1, ~lru[ix][2]}; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin busy <= 0; mreq <= 0; ma <= 0; foreach (vld[i]) vld[i] <= '0; foreach (lru[i]) lru[i] <= '0; end else begin
  if (req && hit && !busy) begin if (we) for (int b=0;b<4;b++) if (be[b]) data[hw][ix][{a[3:2],2'(b),3'b0}+:8] <= wd[b*8+:8]; lru[ix][0] <= hw[1]; if (hw[1]) lru[ix][2] <= hw[0]; else lru[ix][1] <= hw[0]; end
  if (req && !hit && !busy) begin busy <= 1; mreq <= 1; ma <= {a[31:4],4'b0}; end if (mack && busy) begin busy <= 0; mreq <= 0; data[vw][ma[9:4]] <= md; tag[vw][ma[9:4]] <= ma[31:10]; vld[vw][ma[9:4]] <= 1; end end
endmodule
module rob #(N=32)(input logic clk, rst, flush, input logic [1:0] al, input logic [1:0][37:0] ad, output logic [1:0][4:0] ai, input logic [3:0] wb, input logic [3:0][4:0] wi, input logic [3:0][31:0] wv, input logic [3:0] wx, output logic [1:0] cm, output logic [1:0][69:0] cd, output logic [5:0] cnt);
 typedef struct packed {logic done, exc; logic [31:0] val; logic [37:0] inf;} e_t; e_t q [N]; logic [4:0] h, t; assign ai[0] = t, ai[1] = t + 5'd1;
 always_comb begin cm = '0; cd[0] = q[h][69:0]; cd[1] = q[h+5'd1][69:0]; if (cnt != 0 && q[h].done) begin cm[0] = 1; if (cnt > 1 && q[5'(h+1)].done && !q[h].exc) cm[1] = 1; end end
 always_ff @(posedge clk) if (rst | flush) begin h <= 0; t <= 0; cnt <= 0; for (int i=0;i<N;i++) q[i].done <= 0; end else begin for (int i=0;i<2;i++) if (al[i] && cnt <= N-2) begin q[5'(t+i)] <= '{done:0, exc:0, val:0, inf: ad[i]}; end if (cnt <= N-2) t <= t + al[0] + al[1]; h <= h + cm[0] + cm[1]; cnt <= cnt - cm[0] - cm[1] + (cnt <= N-2 ? al[0]+al[1] : 0); for (int i=0;i<4;i++) if (wb[i]) begin q[wi[i]].done <= 1; q[wi[i]].exc <= wx[i]; q[wi[i]].val <= wv[i]; end end
endmodule
module pe (input logic clk, rst, en, ld, input logic signed [7:0] a, b, output logic signed [7:0] ao, bo, output logic signed [31:0] c); always_ff @(posedge clk) if (rst) begin ao<=0;bo<=0;c<=0; end else if (en) begin ao<=a; bo<=b; c <= (ld ? 0 : c) + a*b; end endmodule
module systolic #(N=12)(input logic clk, rst, en, ld, input logic [N-1:0][7:0] a, b, input logic [3:0] r, s, output logic [31:0] o); logic [N:0][7:0] h [N]; logic [N-1:0][7:0] v [N+1]; logic [N-1:0][31:0] c [N]; assign v[0] = b;
 for (genvar i=0;i<N;i++) begin : R assign h[i][0] = a[i]; for (genvar j=0;j<N;j++) begin : C pe p(.clk,.rst,.en,.ld,.a(h[i][j]),.b(v[i][j]),.ao(h[i][j+1]),.bo(v[i+1][j]),.c(c[i][j])); end end assign o = r < N && s < N ? c[r][s] : 0; endmodule
module rtr #(X=0,Y=0)(input logic clk, rst, input logic [4:0] iv, input logic [4:0][19:0] id, output logic [4:0] ir, output logic [4:0] ov, output logic [4:0][19:0] od, input logic [4:0] or_); logic [4:0][19:0] bd; logic [4:0] bv; logic [4:0][4:0] rq, gn; logic [4:0][2:0] p;
 always_comb begin rq='0; for (int i=0;i<5;i++) if (bv[i]) begin if (bd[i][19:18] > X) rq[1][i]=1; else if (bd[i][19:18] < X) rq[2][i]=1; else if (bd[i][17:16] > Y) rq[3][i]=1; else if (bd[i][17:16] < Y) rq[4][i]=1; else rq[0][i]=1; end end
 always_comb begin gn='0; ov='0; od='0; for (int o=0;o<5;o++) begin for (int k=4;k>=0;k--) begin automatic int j = (p[o]+k)%5; if (rq[o][j]) begin gn[o]='0; gn[o][j]=1; od[o]=bd[j]; ov[o]=1; end end end end
 always_comb begin ir='0; for (int i=0;i<5;i++) begin ir[i] = ~bv[i]; for (int o=0;o<5;o++) if (gn[o][i] & or_[o]) ir[i]=1; end end
 always_ff @(posedge clk) if (rst) begin bv<='0; p<='0; bd<='0; end else begin for (int i=0;i<5;i++) if (ir[i]) begin bv[i]<=iv[i]; bd[i]<=id[i]; end for (int o=0;o<5;o++) if (ov[o]&or_[o]) p[o] <= p[o]==4?0:p[o]+1; end endmodule
module noc (input logic clk, rst, input logic [15:0] lv, input logic [15:0][19:0] ld, output logic [15:0] lr, output logic [15:0] ev, output logic [15:0][19:0] ed, input logic [15:0] er); logic [4:0] iv[4][4], ir[4][4], ov[4][4], or_[4][4]; logic [4:0][19:0] id[4][4], od[4][4];
 for (genvar x=0;x<4;x++) for (genvar y=0;y<4;y++) begin : T rtr #(x,y) r(clk,rst,iv[x][y],id[x][y],ir[x][y],ov[x][y],od[x][y],or_[x][y]); localparam I=x*4+y;
  assign iv[x][y] = {y<3 ? ov[x][(y+1)%4][4] : 1'b0, y>0 ? ov[x][(y+3)%4][3] : 1'b0, x<3 ? ov[(x+1)%4][y][2] : 1'b0, x>0 ? ov[(x+3)%4][y][1] : 1'b0, lv[I]}; assign id[x][y] = {od[x][(y+1)%4][4], od[x][(y+3)%4][3], od[(x+1)%4][y][2], od[(x+3)%4][y][1], ld[I]}; assign lr[I]=ir[x][y][0], ev[I]=ov[x][y][0], ed[I]=od[x][y][0];
  assign or_[x][y] = {y>0 ? ir[x][(y+3)%4][4] : 1'b0, y<3 ? ir[x][(y+1)%4][3] : 1'b0, x>0 ? ir[(x+3)%4][y][2] : 1'b0, x<3 ? ir[(x+1)%4][y][1] : 1'b0, er[I]}; end endmodule
module lsq #(N=16)(input logic clk, rst, input logic al, st, input logic [31:0] a, d, input logic [31:0] la, input logic [3:0] h, output logic fwd, output logic [31:0] fd); logic [31:0] qa[N], qd[N]; logic [N-1:0] v; logic [3:0] t;
 always_ff @(posedge clk) if (rst) begin v<=0; t<=0; end else if (al) begin qa[t]<=a; qd[t]<=d; v[t]<=st; t<=t+1; end always_comb begin fwd=0; fd=0; for (int k=0;k<N;k++) begin logic [3:0] j; j=h+4'(k); if (v[j] && qa[j][31:2]==la[31:2]) begin fwd=1; for (int b=0;b<4;b++) if (b >= la[1:0]) fd[b*8+:8]=qd[j][b*8+:8]; end end end endmodule
module barrel512 (input logic [511:0] x, input logic [8:0] s, input logic [1:0] m, output logic [511:0] y, output logic [63:0] k); always_comb begin case (m) 0: y = x << s; 1: y = x >> s; 2: y = $signed(x) >>> s; 3: y = (x << s) | (x >> (512 - s)); endcase for (int i=0;i<64;i++) k[i] = |x[i*8+:8] && i < s; end endmodule
module divpipe #(W=16)(input logic clk, input logic [W-1:0] n, d, output logic [W-1:0] q, r); logic [W-1:0] Q[W+1], D[W+1]; logic [W:0] R[W+1]; always_ff @(posedge clk) begin Q[0]<=n; D[0]<=d; R[0]<=0; for (int i=0;i<W;i++) begin logic [W:0] t; t={R[i][W-1:0],Q[i][W-1]}; D[i+1]<=D[i]; if (t>=D[i]) begin R[i+1]<=t-D[i]; Q[i+1]<={Q[i][W-2:0],1'b1}; end else begin R[i+1]<=t; Q[i+1]<={Q[i][W-2:0],1'b0}; end end end assign q=Q[W], r=R[W][W-1:0]; endmodule
module tcam #(N=64)(input logic clk, we, input logic [5:0] wa, input logic [31:0] wk, wm, k, output logic hit, output logic [5:0] ix); logic [31:0] K[N], M[N]; logic [N-1:0] m; always_ff @(posedge clk) if (we) begin K[wa]<=wk; M[wa]<=wm; end for (genvar i=0;i<N;i++) always_ff @(posedge clk) m[i] <= ((k^K[i])&M[i])==0; always_comb begin hit=|m; ix=0; for (int i=N-1;i>=0;i--) if (m[i]) ix=6'(i); end endmodule
module plic #(N=64)(input logic clk, rst, input logic [N-1:0] src, input logic we, input logic [5:0] wa, input logic [2:0] wp, input logic [N-1:0] en, input logic [2:0] th, output logic irq, output logic [5:0] id, input logic claim, comp, input logic [5:0] cid); logic [N-1:0][2:0] pr; logic [N-1:0] pend, act; logic [2:0] mx;
 always_ff @(posedge clk) if (rst) begin pr<='0; pend<='0; act<='0; end else begin if (we) pr[wa]<=wp; pend <= pend | (src & ~act); if (claim & irq) begin pend[id]<=0; act[id]<=1; end if (comp) act[cid]<=0; end
 always_comb begin mx=th; id=0; irq=0; for (int i=1;i<N;i++) if (pend[i]&en[i]&&pr[i]>mx) begin mx=pr[i]; id=6'(i); irq=1; end end endmodule
module bpred (input logic clk, rst, input logic [31:0] pc, upc, input logic uv, ut, output logic t, output logic [31:0] tgt, input logic [31:0] utgt); logic [1:0] bht[256]; logic [51:0] btb[32]; logic [31:0] bv; logic [7:0] g; wire [7:0] i=pc[9:2]^g, u=upc[9:2]^g; assign t=bht[i][1] & bv[pc[6:2]] & btb[pc[6:2]][51:32]==pc[26:7]; assign tgt=btb[pc[6:2]][31:0];
 always_ff @(posedge clk) if (rst) begin for (int k=0;k<256;k++) bht[k]<=2'b01; bv<=0; g<=0; end else if (uv) begin g<={g[6:0],ut}; if (ut) begin if (bht[u]!=3) bht[u]<=bht[u]+1; btb[upc[6:2]]<={upc[26:7],utgt}; bv[upc[6:2]]<=1; end else if (bht[u]!=0) bht[u]<=bht[u]-1; end endmodule
module scoreboard (input logic clk, rst, input logic [1:0] iv, input logic [1:0][4:0] rd, r1, r2, output logic [1:0] ok, input logic [2:0] cv, input logic [2:0][4:0] cr); logic [31:0] b, bn; always_comb begin bn=b; for (int i=0;i<3;i++) if (cv[i]) bn[cr[i]]=0; for (int i=0;i<2;i++) begin ok[i]=iv[i] & ~bn[r1[i]] & ~bn[r2[i]] & ~bn[rd[i]] & (i==0 | ok[0]); if (ok[i] && rd[i]!=0) bn[rd[i]]=1; end end always_ff @(posedge clk) if (rst) b<=0; else b<=bn; endmodule
