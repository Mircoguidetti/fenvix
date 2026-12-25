module t_ha(input clk, input [7:0] a, output [15:0] o); parameter N = 28; localparam [31:0] K = 32'hffffffff; assign o = K[N +: 8] + a; endmodule
