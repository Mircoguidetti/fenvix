module t_hb(input clk, input [7:0] a, output [15:0] o); parameter N = 40; localparam [31:0] K = 32'hffffffff; assign o = K[N] + a; endmodule
