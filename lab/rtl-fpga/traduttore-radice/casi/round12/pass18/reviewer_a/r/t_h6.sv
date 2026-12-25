module t_h6(input clk, input [7:0] a, output [15:0] o); parameter N = 40; wire [31:0] k5 = 32'hffffffff; assign o = k5[N +: 8] + 3; endmodule
