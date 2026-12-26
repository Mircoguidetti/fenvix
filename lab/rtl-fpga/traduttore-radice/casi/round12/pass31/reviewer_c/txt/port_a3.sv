//C clk=2
module c1(input clk, input logic [3:0] e = 4'd9, output logic [3:0] q); initial q = e; always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, input [3:0] a, output [3:0] y); c1 u0(clk, a, y); endmodule
