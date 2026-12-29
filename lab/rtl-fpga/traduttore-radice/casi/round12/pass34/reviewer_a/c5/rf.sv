
module t(input clk, input [3:0] we, input [3:0][4:0] wa, input [3:0][63:0] wd, input [7:0][4:0] ra, output logic [7:0][63:0] rd); logic [63:0] r [32]; always_ff @(posedge clk) for (int i=0;i<4;i++) if (we[i] && wa[i] != 0) r[wa[i]] <= wd[i]; always_comb for (int k=0;k<8;k++) begin rd[k] = r[ra[k]]; for (int i=0;i<4;i++) if (we[i] && wa[i] == ra[k] && wa[i] != 0) rd[k] = wd[i]; end endmodule
