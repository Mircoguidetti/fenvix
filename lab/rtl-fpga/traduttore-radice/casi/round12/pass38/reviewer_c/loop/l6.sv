module ks(input logic clk, input logic [31:0] a, b, output logic [31:0] s, output logic c); logic [5:0][31:0] g, p; assign g[0] = a & b; assign p[0] = a ^ b;
  for (genvar l=0;l<5;l++) for (genvar i=0;i<32;i++) if (i >= (1<<l)) begin assign g[l+1][i] = g[l][i] | p[l][i] & g[l][i-(1<<l)]; assign p[l+1][i] = p[l][i] & p[l][i-(1<<l)]; end else begin assign g[l+1][i] = g[l][i]; assign p[l+1][i] = p[l][i]; end
  always_ff @(posedge clk) begin s <= p[0] ^ {g[5][30:0], 1'b0}; c <= g[5][31]; end endmodule
module l6(input logic clk, input logic [31:0] a, b, output logic [31:0] s, output logic c); ks u(.*); endmodule
