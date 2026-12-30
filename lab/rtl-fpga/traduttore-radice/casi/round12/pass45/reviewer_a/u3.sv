module u3 #(parameter N = 16)(input clk, rst_n, input [N-1:0] vi, input [N-1:0][7:0] dst, input [N-1:0][31:0] d, input [N-1:0] rdy, output logic [N-1:0][31:0] q, output logic [N-1:0] vo, st);
 typedef struct packed {logic [1:0] c; logic [3:0][31:0] f;} f_t; f_t q_ [N], n [N];
 always_comb begin n = q_; st = '0; for (int o = 0; o < N; o++) if (rdy[o] && n[o].c != 0) begin for (int j = 0; j < 3; j++) n[o].f[j] = n[o].f[j+1]; n[o].c--; end
  for (int i = 0; i < N; i++) if (vi[i]) begin if (n[dst[i] % N].c == 3) st[i] = 1; else begin n[dst[i] % N].f[n[dst[i] % N].c] = d[i]; n[dst[i] % N].c++; end end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) q_ <= '{default:'0}; else q_ <= n;
 always_comb for (int i = 0; i < N; i++) begin q[i] = q_[i].f[0]; vo[i] = q_[i].c != 0; end
endmodule
