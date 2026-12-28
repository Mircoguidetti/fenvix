// b14 driven part inside an array of vectors
module s(input [3:0] a, output [3:0] q); assign q = a; endmodule
module t(input clk, input [7:0] a, output [7:0] y, output reg [7:0] r); logic [7:0] w [0:1] = '{8'h39, 8'h47}; s u(a[3:0], w[0][3:0]); always @(posedge clk) r <= w[0]; assign y = w[1]; endmodule
