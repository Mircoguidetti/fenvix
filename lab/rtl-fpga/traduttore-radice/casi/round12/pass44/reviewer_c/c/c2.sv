// fp8 (E4M3/E5M2) decode/encode, fp16 dot product with aligned accumulation in fixed point
package f8;
 typedef enum logic {E4M3, E5M2} fmt_e; typedef struct packed {logic sgn; logic signed [5:0] ex; logic [3:0] man; logic nan; logic inf; logic zero;} unp_t;
 function automatic unp_t unpack8(logic [7:0] x, fmt_e f); unp_t u; logic [2:0] m; int unsigned lz; u = '0; u.sgn = x[7];
   if (f == E4M3) begin u.nan = &x[6:0]; u.zero = x[6:0] == 0; if (x[6:3] == 0) begin m = x[2:0]; lz = 0; for (int i = 2; i >= 0; i--) begin if (m[i]) break; lz++; end u.man = {1'b0, m} << (lz + 1); u.ex = 6'(-6 - int'(lz) - 1); end else begin u.man = {1'b1, x[2:0]}; u.ex = 6'(int'(x[6:3]) - 7); end end
   else begin u.nan = &x[6:2] && x[1:0] != 0; u.inf = &x[6:2] && x[1:0] == 0; u.zero = ~|x[6:0]; if (x[6:2] == 0) begin u.man = x[1] ? {1'b1, x[0], 2'b0} : 4'b1000; u.ex = x[1] ? -6'sd15 : -6'sd16; end else begin u.man = {1'b1, x[1:0], 1'b0}; u.ex = 6'($signed({1'b0, x[6:2]}) - 6'sd15); end end
   return u; endfunction
endpackage
module c2 import f8::*; #(parameter int N = 4) (input logic clk, input logic rst, input fmt_e fmt, input logic en, clr, input logic [N-1:0][7:0] a, b, output logic signed [47:0] acc, output logic nan, output logic [15:0] h, output logic [7:0] f43);
  unp_t ua [N], ub [N]; logic signed [47:0] t [N]; logic signed [47:0] s; logic anynan, clrq, enq;
  for (genvar i = 0; i < N; i++) begin : d assign ua[i] = unpack8(a[i], fmt); assign ub[i] = unpack8(b[i], fmt);
    always_ff @(posedge clk) begin automatic logic [7:0] p = ua[i].man * ub[i].man; automatic logic signed [6:0] e = 7'(ua[i].ex) + 7'(ub[i].ex); automatic logic [47:0] mg;
      if (ua[i].zero | ub[i].zero) mg = 0; else if (e >= -18) mg = 48'(p) << (e + 18 > 39 ? 39 : e + 18); else mg = 48'(p) >> -(e + 18);
      t[i] <= ua[i].sgn ^ ub[i].sgn ? -$signed(mg) : $signed(mg); end end
  always_ff @(posedge clk) begin anynan <= 0; for (int i = 0; i < N; i++) if (ua[i].nan || ub[i].nan || ua[i].inf || ub[i].inf) anynan <= 1; enq <= en & ~rst; clrq <= clr; end
  always_comb begin s = '0; for (int i = 0; i < N; i++) s += t[i]; end
  always_ff @(posedge clk) if (rst) begin acc <= '0; nan <= 0; end else if (enq) begin acc <= (clrq ? 48'sd0 : acc) + s; nan <= anynan | (nan & ~clrq); end
  // to fp16, RNE, lsb weight 2^-24
  always_comb begin : tofp16 logic [47:0] m; logic [5:0] lz; logic [47:0] n; logic signed [7:0] e; logic g, st; logic [15:0] r;
    m = acc[47] ? -acc : acc; lz = 6'd48; for (int i = 47; i >= 0; i--) if (m[i]) begin lz = 6'(47 - i); break; end
    n = m << lz; e = 8'sd23 - 8'(lz) + 8'sd15; h = '0; r = '0; g = 0; st = 0;
    if (nan) h = 16'h7e00; else if (m == 0) h = {acc[47], 15'h0};
    else if (e <= 0) begin n = n >> (1 - e); g = n[36]; st = |n[35:0]; r = {6'b0, n[46:37]}; h = r + 16'(g & (st | n[37])); h[15] = acc[47]; end
    else begin g = n[36]; st = |n[35:0]; r = {1'b0, e[4:0], n[46:37]} + 16'(g & (st | n[37])); h = (e >= 31 || r[14:10] == 31) ? 16'h7c00 : r; h[15] = acc[47]; end end
  function automatic logic [7:0] enc43(logic [15:0] x); logic signed [6:0] e; logic [3:0] m; logic [10:0] f; 
    e = $signed({2'b0, x[14:10]}) - 7'sd8; f = {1'b1, x[9:0]};
    if (&x[14:10]) return {x[15], 7'h7f};
    if (e >= 16) return {x[15], 7'h7e};
    if (e <= 0) begin if (e < -3) return {x[15], 7'h0}; f = f >> (1 - e); m = {1'b0, f[9:7]} + 4'(f[6] & (|f[5:0] | f[7])); return {x[15], 3'b0, m}; end
    m = {1'b0, f[9:7]} + 4'(f[6] & (|f[5:0] | f[7])); 
    if (m[3]) e = e + 1; if (e >= 16 || e == 15 && m[2:0] == 7) return {x[15], 7'h7e}; return {x[15], e[3:0], m[2:0]}; endfunction
  assign f43 = enc43(h);
endmodule
