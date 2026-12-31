// posit16 decode/encode and log number units: regime by loops with break, variable packs, signed exponent split
package pz; typedef struct packed { logic s, z, nar; logic signed [6:0] sc; logic [12:0] fr; } pd_t;
  function automatic pd_t dec(input logic [15:0] p); logic [15:0] a; logic [14:0] t; int r; logic [14:0] sh; dec = '0; dec.s = p[15]; dec.z = p == 0; dec.nar = p == 16'h8000; a = p[15] ? -p : p; t = a[14:0]; r = 0;
    for (int i = 14; i >= 0; i--) begin if (t[i] != t[14]) break; r++; end
    sh = t << (r + 1); dec.sc = 7'(((t[14] ? r - 1 : -r) <<< 1)) + 7'(sh[14]); dec.fr = {sh[13:1]}; return dec; endfunction
  function automatic logic [15:0] enc(input logic s, input logic signed [7:0] sc, input logic [27:0] f); logic signed [6:0] k; logic e; logic [47:0] w; int n; logic [15:0] r; logic rn; k = 7'(sc >>> 1); e = sc[0]; w = '0;
    if (k >= 0) begin n = k > 14 ? 15 : k + 1; for (int i = 0; i < 48; i++) w[i] = i >= 48 - n; w |= {1'b0, e, f, 18'b0} >> n; end else begin n = -k > 14 ? 14 : -k; w = {1'b1, e, f, 18'b0} >> n; end
    rn = w[32] & (w[33] | (|w[31:0])); r = {1'b0, w[47:33]} + 16'(rn); if (r[15]) r = 16'h7fff; if (r == 0) r = 1; return s ? -r : r; endfunction
endpackage
module e01 import pz::*; #(parameter int N = 4) (input logic clk, input logic [N-1:0][15:0] a, b, output logic [N-1:0][15:0] y, output pd_t [N-1:0] dq);
  for (genvar i = 0; i < N; i++) begin : l pd_t x, w; logic [27:0] pr; logic signed [7:0] s; logic zz, nn, sg; 
    always_ff @(posedge clk) begin x <= dec(a[i]); w <= dec(b[i]); end assign dq[i] = x;
    always_ff @(posedge clk) begin pr <= {1'b1, x.fr} * {1'b1, w.fr}; s <= 8'(x.sc) + 8'(w.sc); zz <= x.z | w.z; nn <= x.nar | w.nar; sg <= x.s ^ w.s;
      y[i] <= nn ? 16'h8000 : zz ? 16'h0 : enc(sg, pr[27] ? s + 8'sd1 : s, pr[27] ? {pr[26:0], 1'b0} : {pr[25:0], 2'b0}); end end
endmodule
