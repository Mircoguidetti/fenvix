module t #(parameter N = 128, KW = 16) (input logic clk, clr, v, input logic [KW-1:0] k, input logic [31:0] d, output logic [N-1:0][KW-1:0] ok, output logic [N-1:0][31:0] od);
  typedef struct packed { logic v; logic [KW-1:0] k; logic [31:0] d; } e_t; e_t q [N]; int p;
  always_ff @(posedge clk) if (clr) for (int i = 0; i < N; i++) q[i] = '0; else if (v) begin p = N; for (int i = N-1; i >= 0; i--) if (!q[i].v || k < q[i].k) p = i; for (int i = N-1; i > 0; i--) if (i > p) q[i] = q[i-1]; if (p < N) q[p] = '{1'b1, k, d}; end
  always_comb for (int i = 0; i < N; i++) begin ok[i] = q[i].k; od[i] = q[i].d; end
endmodule
