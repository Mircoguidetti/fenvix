module t_f2(input clk, input [7:0] a, output [15:0] o); wire signed [31:0] k1 = 32'h80000000, k5 = 32'hffffffff; wire [31:0] k3 = 1; assign o = k3 + k5[k1 -: 18]; endmodule
