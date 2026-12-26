interface i(input [3:0] a, b); wire [3:0] w; assign w = a; assign w = b; endinterface
module t_ta3(input clk, input [3:0] a, b, output [3:0] o); i x(a, b); assign o = x.w; endmodule
