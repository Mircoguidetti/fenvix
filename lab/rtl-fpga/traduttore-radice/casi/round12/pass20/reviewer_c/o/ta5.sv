module d(input [3:0] a, output [3:0] y); assign y = a; endmodule
module t_ta5(input clk, input [3:0] a, b, output [3:0] o); wire [3:0] w; d u(a, w); assign w = b; assign o = w; endmodule
