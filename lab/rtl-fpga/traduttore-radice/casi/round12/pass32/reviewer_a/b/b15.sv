// b15 array with two parts driven whose sum is the size
module s(input [7:0] a, output [7:0] q); assign q = a; endmodule
module t(input clk, input [7:0] a, output [7:0] y, output [7:0] z, output reg [7:0] r); logic [7:0] w [0:1] = '{8'h39, 8'h47}; s u(a, w[0]); initial r = w[1]; always @(posedge clk) r <= r + 1; assign y = w[1]; assign z = w[0]; endmodule
