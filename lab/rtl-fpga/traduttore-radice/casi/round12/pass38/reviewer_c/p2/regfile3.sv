module regfile3(input logic clk, rst_n, input logic [2:0][4:0] ra, output logic [2:0][31:0] rd, input logic [1:0] we, input logic [1:0][4:0] wa, input logic [1:0][31:0] wd, input logic [1:0][3:0] be);
  logic [31:1][31:0] rf; logic [31:0][31:0] v; assign v = {rf, 32'h0};
  for (genvar r=1;r<32;r++) always_ff @(posedge clk or negedge rst_n) if (!rst_n) rf[r] <= '0; else for (int p=0;p<2;p++) if (we[p] && wa[p]==r) for (int b=0;b<4;b++) if (be[p][b]) rf[r][8*b+:8] <= wd[p][8*b+:8];
  for (genvar p=0;p<3;p++) always_comb begin rd[p] = v[ra[p]]; for (int w=0;w<2;w++) if (we[w] && wa[w]==ra[p] && ra[p]!=0) for (int b=0;b<4;b++) if (be[w][b]) rd[p][8*b+:8] = wd[w][8*b+:8]; end
endmodule
