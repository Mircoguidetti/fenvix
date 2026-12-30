// bf16 -> int8 quant, bf16 multiplier, fused accumulate with alignment to max exponent, 32 lanes
package bf; typedef struct packed {logic s; logic [7:0] e; logic [6:0] m;} bf_t; typedef struct packed {logic s; logic signed [9:0] e; logic [15:0] m;} pr_t;
 function automatic pr_t mul(bf_t a, b); pr_t r; r.s = a.s ^ b.s; r.m = (a.e == 0 || b.e == 0) ? '0 : {|a.e, a.m} * {|b.e, b.m}; r.e = $signed({2'b0, a.e}) + $signed({2'b0, b.e}) - 10'sd127; return r; endfunction endpackage
module c06 import bf::*; #(parameter int N = 32) (input logic clk, rst_n, iv, last, input bf_t [N-1:0] a, b, output bf_t y, output logic ov);
  pr_t p [N]; logic signed [9:0] em; logic signed [37:0] al [N], sm, s_q; logic signed [9:0] e_q, e1; logic v1, v2, l1; 
  always_comb begin em = -10'sd512; for (int i = 0; i < N; i++) if (p[i].m != 0 && p[i].e > em) em = p[i].e; sm = '0;
    for (int i = 0; i < N; i++) begin automatic logic [9:0] d = 10'(em - p[i].e); automatic logic signed [37:0] x = {6'b0, p[i].m, 16'b0}; al[i] = d > 31 ? '0 : x >>> d[4:0]; if (p[i].s) al[i] = -al[i]; sm += al[i]; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin v1 <= 0; v2 <= 0; l1 <= 0; s_q <= 0; e_q <= 0; end else begin v1 <= iv; v2 <= v1; for (int i = 0; i < N; i++) p[i] <= mul(a[i], b[i]); if (v1) begin s_q <= sm; e_q <= em; end end
  always_comb begin automatic logic [37:0] m = s_q < 0 ? -s_q : s_q; automatic int lz = 38; automatic logic [37:0] n; automatic logic signed [10:0] e; for (int i = 0; i < 38; i++) if (m[i]) lz = 37 - i; n = m << lz; e = 11'(e_q) + 11'sd7 - 11'(lz); 
    y = m == 0 || e <= 0 ? '{s: s_q[37], default: '0} : e >= 255 ? '{s: s_q[37], e: 8'hff, m: '0} : '{s: s_q[37], e: e[7:0], m: n[36:30]}; end
  assign ov = v2;
endmodule
