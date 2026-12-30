// register file of flops 128 x 64, 8 read 4 write ports, written as loops, with forwarding
module t04 #(parameter D = 128, W = 64, R = 8, P = 4) (input logic clk, rst_n, input logic [P-1:0] we, input logic [P-1:0][$clog2(D)-1:0] wa, input logic [P-1:0][W-1:0] wd, input logic [R-1:0][$clog2(D)-1:0] ra, output logic [R-1:0][W-1:0] rd);
  logic [W-1:0] m [D];
  for (genvar g = 0; g < D; g++) begin : f always_ff @(posedge clk or negedge rst_n) if (!rst_n) m[g] <= '0; else for (int p = 0; p < P; p++) if (we[p] && wa[p] == g) m[g] <= wd[p]; end
  always_comb for (int r = 0; r < R; r++) begin rd[r] = m[ra[r]]; for (int p = 0; p < P; p++) if (we[p] && wa[p] == ra[r]) rd[r] = wd[p]; end
endmodule
