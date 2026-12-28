// b13 driven all by a 2D element
module s(input [3:0] a, output [3:0] q); assign q = a; endmodule
module t(input clk, input [7:0] a, output [7:0] y, output reg [7:0] r); logic [1:0][3:0] w = 8'h39; s u(a[3:0], w[0]); s v(a[7:4], w[1]); always @(posedge clk) r <= w; assign y = w; endmodule
