module s(input [1:0] d, output [1:0] q); assign q = d; endmodule
module t(input clk, input [1:0] a, input [1:0] d, output [3:0] y); wire [3:0] m; s u(d, m[3 +: 2]); assign m[2:0] = {a[0], d}; assign y = m; endmodule
