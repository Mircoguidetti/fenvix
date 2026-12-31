//C e03 clk=2
// issue queue: wakeup by tag broadcast, collapse, select oldest 2, unpacked arrays of structs
package iq; typedef struct packed { logic v; logic [6:0] d, s0, s1; logic r0, r1; logic [31:0] pl; } ent_t; endpackage
module e03 import iq::*; #(parameter N = 64, D = 2, WB = 4)(input clk, rst_n, input ent_t in [D], output logic full, input logic [WB-1:0] wv, input logic [6:0] wt [WB], output ent_t is [2], output logic [1:0] iv, input fl);
  ent_t q [N], n [N+D], w [N]; logic [N-1:0] rdy, s0, s1; logic [$clog2(N+D):0] k;
  always_comb begin
    for (int i = 0; i < N; i++) begin w[i] = q[i]; for (int b = 0; b < WB; b++) if (wv[b]) begin if (q[i].s0 == wt[b]) w[i].r0 = 1; if (q[i].s1 == wt[b]) w[i].r1 = 1; end rdy[i] = q[i].v & q[i].r0 & q[i].r1; end
    s0 = rdy & -rdy; s1 = (rdy & ~s0) & -(rdy & ~s0); iv = {|s1, |s0}; is[0] = '0; is[1] = '0;
    for (int i = 0; i < N; i++) begin if (s0[i]) is[0] = q[i]; if (s1[i]) is[1] = q[i]; end
    for (int i = 0; i < N + D; i++) n[i] = '0;
    k = '0; for (int i = 0; i < N; i++) if (q[i].v && !s0[i] && !s1[i]) begin n[k] = w[i]; k++; end
    full = k > N - D; if (!full) for (int i = 0; i < D; i++) if (in[i].v) begin n[k] = in[i]; k++; end
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < N; i++) q[i] <= '0; else if (fl) for (int i = 0; i < N; i++) q[i].v <= 0; else for (int i = 0; i < N; i++) q[i] <= n[i];
endmodule
