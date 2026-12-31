module t #(parameter N = 128, P = 16, W = 96) (input logic clk, rst_n, input logic [P-1:0] iv, input logic [P-1:0][W-1:0] id, input logic [N-1:0] kill, output logic [N-1:0] v, output logic [P-1:0][W-1:0] od, output logic [$clog2(N):0] cnt);
  typedef struct packed { logic v; logic [W-1:0] d; } e_t; e_t q [N], n [N]; logic [$clog2(N):0] k;
  always_comb begin for (int i = 0; i < N; i++) n[i] = '0; k = '0; for (int i = 0; i < N; i++) if (q[i].v && !kill[i]) begin n[k[$clog2(N)-1:0]] = q[i]; k = k + 1'b1; end for (int p = 0; p < P; p++) if (iv[p] && k < N) begin n[k[$clog2(N)-1:0]] = '{1'b1, id[p]}; k = k + 1'b1; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < N; i++) q[i] <= '0; else q <= n; always_comb begin cnt = '0; for (int i = 0; i < N; i++) begin v[i] = q[i].v; cnt += q[i].v; end for (int p = 0; p < P; p++) od[p] = q[p].d; end
endmodule
