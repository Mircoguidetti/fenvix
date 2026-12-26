//C clk=2
module c1(input clk, input logic [3:0] e = 4'd9, output logic [3:0] q); initial begin q = 0; if (e[0]) q = 5; end always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, output [3:0] y); logic [3:0] z = 2; c1 u0(clk, z, y); endmodule
