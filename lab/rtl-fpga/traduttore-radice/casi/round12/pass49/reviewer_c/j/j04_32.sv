//C j04 clk=2
// top-k tracker: K sorted entries, L new values a cycle, insertion one after the other with shift and break
package kp; typedef struct packed { logic v; logic signed [15:0] s; logic [9:0] i; } k_t; endpackage
module j04 import kp::*; #(parameter K = 32, L = 8)(input clk, rst_n, clr, input [L-1:0] v, input signed [L-1:0][15:0] x, input [6:0] base, output k_t [K-1:0] o);
  k_t t [K], n [K]; k_t e;
  always_comb begin for (int i = 0; i < K; i++) n[i] = t[i];
    for (int l = 0; l < L; l++) if (v[l]) begin e = '{v: 1'b1, s: x[l], i: {base, 3'(l)}}; for (int i = 0; i < K; i++) if (!n[i].v || $signed(e.s) > $signed(n[i].s)) begin for (int j = K-1; j > i; j--) n[j] = n[j-1]; n[i] = e; break; end end
    for (int i = 0; i < K; i++) o[i] = t[i]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < K; i++) t[i] <= '0; else if (clr) for (int i = 0; i < K; i++) t[i].v <= 0; else for (int i = 0; i < K; i++) t[i] <= n[i];
endmodule
