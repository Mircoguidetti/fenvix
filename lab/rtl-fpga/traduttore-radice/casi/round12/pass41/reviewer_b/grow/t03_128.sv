// regfile 64x64 6R 3W with bypass, async reset
module t03_128 #(parameter N=128)(input logic clk, rst_n, input logic [2:0] we, input logic [2:0][$clog2(N)-1:0] wa, input logic [2:0][63:0] wd, input logic [2:0][7:0] be, input logic [5:0][$clog2(N)-1:0] ra, output logic [5:0][63:0] rd);
 logic [63:0] rf [N]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) foreach (rf[i]) rf[i] <= '0; else for (int p=0;p<3;p++) if (we[p]) for (int b=0;b<8;b++) if (be[p][b]) rf[wa[p]][b*8 +: 8] <= wd[p][b*8 +: 8];
 always_comb for (int r=0;r<6;r++) begin rd[r] = rf[ra[r]]; for (int p=0;p<3;p++) if (we[p] && wa[p]==ra[r]) for (int b=0;b<8;b++) if (be[p][b]) rd[r][b*8 +: 8] = wd[p][b*8 +: 8]; end endmodule
