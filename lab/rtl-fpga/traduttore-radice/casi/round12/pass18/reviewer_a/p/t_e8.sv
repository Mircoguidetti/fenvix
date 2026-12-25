module t_e8(input clk, input [7:0] a, output [15:0] o); wire [2:0] k1 = 3; wire [31:0] k5 = 32'hffffffff; assign o = k5[k1 -: 8] + a; endmodule
