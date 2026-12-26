//C clk=2
module c1(input clk, input logic [3:0] e = 4'd9, output logic [3:0] q); initial q = e; always_ff @(posedge clk) q <= q + 1; endmodule
module c2(input clk, input logic [3:0] f = 4'd7, output logic [3:0] q); c1 u(clk, f, q); endmodule
module t(input clk, output [3:0] y); c2 u0(clk, , y); endmodule
