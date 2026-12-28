// b20 same, two levels
module s(input clk, input [3:0] a, output logic [3:0] q); always @(posedge clk) q <= a; endmodule
module m(input clk, input [3:0] a, output [3:0] q); s u(clk, a, q); endmodule
module t(input clk, input [3:0] a, output [3:0] y); logic [3:0] w = 4'd2; m u(clk, a, w); assign y = w; endmodule
