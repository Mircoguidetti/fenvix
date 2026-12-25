module t(input clk, input [7:0] a, b, output [7:0] o); let mx(x,y) = x > y ? x : y; assign o = mx(a,b) + mx(b, 8'd9); endmodule
