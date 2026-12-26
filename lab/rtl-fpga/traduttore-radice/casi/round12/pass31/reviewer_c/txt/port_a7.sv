//C clk=2
module c1(input clk, input logic [1:0][3:0] e = 8'h97, output logic [7:0] q); initial q = e; always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [7:0] y); logic [3:0] z = 2; always_ff @(posedge clk) z <= z + 1; c1 u0(clk, {z, 4'd3}, y); endmodule
