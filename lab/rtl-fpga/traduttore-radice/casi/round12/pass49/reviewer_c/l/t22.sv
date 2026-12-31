//C t22 clk=2
module t22 #(parameter N = 64, M = 16)(input clk, rst_n, input [M-1:0] wv, input [M-1:0][5:0] wa, input [M-1:0][127:0] wd, input [M-1:0][5:0] ra, output logic [M-1:0][127:0] rd, input [N-1:0] cl);
  logic [127:0] m [N]; logic [N-1:0] v;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) v <= '0; else begin v <= v & ~cl; for (int p = 0; p < M; p++) if (wv[p]) begin m[wa[p]] <= wd[p]; v[wa[p]] <= 1; end end
  always_comb for (int p = 0; p < M; p++) begin rd[p] = v[ra[p]] ? m[ra[p]] : '0; for (int k = 0; k < M; k++) if (wv[k] && wa[k] == ra[p]) rd[p] = wd[k]; end
endmodule
