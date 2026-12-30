// vector register file 32 x 1024 bits, 4 read ports with bypass, 2 write ports with byte masks, scoreboard
module t07 #(parameter V = 4096) (input logic clk, rst_n, input logic [1:0] we, input logic [1:0][4:0] wa, input logic [1:0][V/8-1:0] wm, input logic [1:0][V-1:0] wd, input logic [3:0][4:0] ra, output logic [3:0][V-1:0] rd, input logic iss, input logic [4:0] idst, output logic [31:0] sb, output logic [3:0] haz);
  logic [V-1:0] rf [32];
  always_ff @(posedge clk) for (int p = 0; p < 2; p++) if (we[p]) for (int b = 0; b < V/8; b++) if (wm[p][b]) rf[wa[p]][b*8 +: 8] <= wd[p][b*8 +: 8];
  always_comb for (int r = 0; r < 4; r++) begin rd[r] = rf[ra[r]]; for (int p = 0; p < 2; p++) if (we[p] && wa[p] == ra[r]) for (int b = 0; b < V/8; b++) if (wm[p][b]) rd[r][b*8 +: 8] = wd[p][b*8 +: 8]; haz[r] = sb[ra[r]]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) sb <= '0; else begin for (int p = 0; p < 2; p++) if (we[p]) sb[wa[p]] <= 1'b0; if (iss) sb[idst] <= 1'b1; end
endmodule
