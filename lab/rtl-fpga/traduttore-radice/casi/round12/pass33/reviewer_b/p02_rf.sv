module t #(parameter N = 64, W = 64, R = 8, WR = 4)(input clk, rst, input [WR-1:0] we, input [WR-1:0][5:0] wa, input [WR-1:0][W-1:0] wd, input [R-1:0][5:0] ra, output logic [R-1:0][W-1:0] rd);
  logic [N-1:0][W-1:0] rf; always_ff @(posedge clk) if (rst) rf <= '0; else for (int i = 0; i < WR; i++) if (we[i] && wa[i] != 0) rf[wa[i]] <= wd[i];
  always_comb for (int i = 0; i < R; i++) begin rd[i] = rf[ra[i]]; for (int j = 0; j < WR; j++) if (we[j] && wa[j] == ra[i] && wa[j] != 0) rd[i] = wd[j]; end
endmodule
