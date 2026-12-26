//C clk=2
module c1(input clk, input logic [3:0] e = 4'd9, output logic [3:0] q); initial q = e; always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [3:0] y); logic [3:0] z = 2; always_ff @(posedge clk) z <= z + 1; c1 u0(clk, z, y); endmodule
