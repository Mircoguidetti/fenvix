module t_wf(input clk, input [7:0] a, output [7:0] y, z); wire [31:0] s = 32'd33; wire [63:0] t = 64'h1_0000_0001; assign y = a << s; assign z = a << t; endmodule
