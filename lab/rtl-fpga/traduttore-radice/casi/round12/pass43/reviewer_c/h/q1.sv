// quantisation unit: per-channel scale, rounding modes, asymmetric zero point; int4 unpack; block floating point align; stochastic round LFSR
package qp; typedef enum logic [1:0] {RNE, RTZ, RUP, RSTO} rnd_e; parameter int CH = 8;
 typedef struct packed { logic signed [15:0] mult; logic [5:0] sh; logic signed [8:0] zp; } qpar_t;
 function automatic logic signed [7:0] requant(input logic signed [31:0] x, input qpar_t p, input rnd_e m, input logic [31:0] r);
  logic signed [47:0] pr; logic signed [47:0] q; logic g, s; logic inc;
  pr = x * p.mult; q = pr >>> p.sh;
  g = p.sh == 0 ? 1'b0 : pr[p.sh - 1]; s = p.sh > 1 ? |(pr & ((48'd1 << (p.sh - 1)) - 1)) : 1'b0;
  unique case (m) RNE: inc = g & (s | q[0]); RTZ: inc = pr[47] & (g | s); RUP: inc = g; RSTO: inc = (pr & ((48'd1 << p.sh) - 1)) > (48'(r) & ((48'd1 << p.sh) - 1)); endcase
  q = q + inc + p.zp;
  if (q > 127) return 8'sd127; if (q < -128) return -8'sd128; return q[7:0];
 endfunction
endpackage
module q1 import qp::*; (input logic clk, rst_n, input logic pw, input logic [2:0] pa, input logic [30:0] pd, input logic v, input logic signed [CH-1:0][31:0] x, input rnd_e m, input logic [31:0] i4, output logic signed [CH-1:0][7:0] y, output logic vo, output logic signed [7:0] up [8], output logic [CH-1:0][11:0] bfp, output logic signed [5:0] emax);
 qpar_t par [CH]; logic [31:0] lf; logic signed [31:0] xq [CH]; logic vq; rnd_e mq;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) lf <= 32'hACE1; else lf <= {lf[30:0], lf[31] ^ lf[21] ^ lf[1] ^ lf[0]};
 always_ff @(posedge clk) begin if (pw) par[pa] <= pd; if (v) begin mq <= m; for (int i = 0; i < CH; i++) xq[i] <= x[i]; end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) {vq, vo} <= '0; else {vo, vq} <= {vq, v};
 always_ff @(posedge clk) if (vq) for (int i = 0; i < CH; i++) y[i] <= requant(xq[i], par[i], mq, lf ^ {4{8'(i)}});
 always_comb for (int i = 0; i < 8; i++) up[i] = 8'(signed'(i4[4*i +: 4])) <<< 4;
 function automatic logic [5:0] nsh(input logic signed [31:0] a); nsh = 6'd31; for (int b = 0; b < 31; b++) if (a[b] != a[31]) nsh = 6'(30 - b); endfunction
 logic [5:0] mn; always_comb begin mn = '1; foreach (xq[i]) if (nsh(xq[i]) < mn) mn = nsh(xq[i]); emax = signed'(6'd31 - mn); foreach (xq[i]) bfp[i] = 12'((xq[i] <<< mn) >>> 20); end
endmodule
