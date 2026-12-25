module p2(input clk, input [7:0] wen, input [7:0][5:0] wa, input [7:0][63:0] wd, input [15:0][5:0] ra, output logic [15:0][63:0] rd); logic [63:0] x [64];
 always_ff @(posedge clk) for (int p=0;p<8;p++) if (wen[p] && wa[p]!=0) x[wa[p]] <= wd[p]; always_comb for (int r=0;r<16;r++) begin rd[r]=x[ra[r]]; for (int p=0;p<8;p++) if (wen[p]&&wa[p]==ra[r]&&ra[r]!=0) rd[r]=wd[p]; end endmodule
