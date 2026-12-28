// b4 vector driven through concat and part
module s(input [4:0] a, output [4:0] q); assign q = a; endmodule
module s4(input [3:0] a, output [3:0] q); assign q = a; endmodule
module t(input clk, input [7:0] a, output [7:0] y, output z, output reg [7:0] r); logic [7:0] w = 8'h33; logic zz; s u(a[4:0], {w[3:0], zz}); s4 v(a[7:4], w[7:4]); always @(posedge clk) r <= w; assign y = w; assign z = zz; endmodule
