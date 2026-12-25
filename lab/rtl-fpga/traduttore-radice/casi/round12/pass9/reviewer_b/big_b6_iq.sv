module t(input clk, input rst_n, input push, input [6:0] s0, s1, dst, input [3:0] wbv, input [3:0][6:0] wbt, input deq, output logic gnt, output logic [6:0] o0, o1, od, output logic full);
  typedef struct packed { logic v; logic r0, r1; logic [6:0] s0, s1, d; } e_t; e_t q[32], n[32]; logic [31:0] rdy; logic [4:0] sel, fr;
  always_comb begin n = q; full = 1; fr = 0; for (int i = 31; i >= 0; i--) if (!q[i].v) begin full = 0; fr = 5'(i); end
    for (int i = 0; i < 32; i++) begin rdy[i] = q[i].v & q[i].r0 & q[i].r1; for (int w = 0; w < 4; w++) begin if (wbv[w] && wbt[w] == q[i].s0) n[i].r0 = 1; if (wbv[w] && wbt[w] == q[i].s1) n[i].r1 = 1; end end
    gnt = |rdy; sel = 0; for (int i = 31; i >= 0; i--) if (rdy[i]) sel = 5'(i); if (gnt && deq) n[sel].v = 0; if (push && !full) n[fr] = '{v: 1, r0: s0 == 0, r1: s1 == 0, s0: s0, s1: s1, d: dst}; end
  assign {o0, o1, od} = {q[sel].s0, q[sel].s1, q[sel].d};
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < 32; i++) q[i] <= '0; else q <= n;
endmodule
