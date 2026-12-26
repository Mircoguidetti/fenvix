module t_tri(input clk, input e1, e2, input [3:0] a, b, output [3:0] o); wire [3:0] bus; assign bus = e1 ? a : 4'bz; assign bus = e2 ? b : 4'bz; assign o = bus; endmodule
