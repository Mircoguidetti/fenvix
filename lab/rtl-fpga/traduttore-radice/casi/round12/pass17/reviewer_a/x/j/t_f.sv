module t_f(input clk, input [3:0] a, input s, output o); wire [3:0] n = s ? 4'bxx00 : a; assign o = n == 4'b0000; endmodule
