module t_e2(input clk, input [7:0] a, output [15:0] o); wire [31:0] k3 = 32'hffffffff; wire signed [31:0] k5 = 32'hffffffff; assign o = k3 << k5; endmodule
