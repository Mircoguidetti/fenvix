//C clk=2
module c1(input clk, input logic [3:0] e = 4'd9, output logic [3:0] q); initial q = e; always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, input a, output [3:0] y); logic [3:0] z; always_latch if (a) z = 5;  c1 u0(clk, z, y); endmodule
