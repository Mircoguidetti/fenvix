// regfile + bypass + forwarding, two write ports, generate of enables, reset of one part
module f03(input clk, rst, input [1:0] we, input [1:0][3:0] wa, input [1:0][31:0] wd, input [2:0][3:0] ra, output logic [2:0][31:0] rd, output logic [15:0] busy);
  logic [31:0] rf [16];
  always_ff @(posedge clk) begin for (int i = 0; i < 2; i++) if (we[i] && wa[i] != 0) rf[wa[i]] <= wd[i]; if (rst) for (int i = 0; i < 16; i++) rf[i] <= 0; end
  always_comb for (int r = 0; r < 3; r++) begin rd[r] = rf[ra[r]]; for (int i = 0; i < 2; i++) if (we[i] && wa[i] == ra[r] && ra[r] != 0) rd[r] = wd[i]; end
  for (genvar g = 0; g < 16; g++) always_ff @(posedge clk or posedge rst) if (rst) busy[g] <= 0; else if (we[0] && wa[0] == g) busy[g] <= 1; else if (we[1] && wa[1] == g) busy[g] <= 0;
endmodule
