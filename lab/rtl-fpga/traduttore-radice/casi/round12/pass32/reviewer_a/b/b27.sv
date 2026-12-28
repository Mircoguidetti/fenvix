// b27 reset gives it another value
module s(input clk, input rst, input [3:0] a, output logic [3:0] q); always @(posedge clk or posedge rst) if (rst) q <= 7; else q <= a; endmodule
module t(input clk, input rst, input [3:0] a, output [3:0] y); logic [3:0] w = 4'd2; s u(clk, rst, a, w); assign y = w; endmodule
