module t_h1(input clk, input [7:0] a, output [15:0] o); wire [31:0] k1 = 32'd64, k5 = 32'hffffffff; assign o = k5[k1 -: 18] + 3; endmodule
module t_h2(input clk, input [7:0] a, output [15:0] o); wire [31:0] k1 = 32'd64, k5 = 32'hffffffff; assign o = k5[k1 -: 18] + 32'd3; endmodule
module t_h3(input clk, input [7:0] a, output [15:0] o); wire [31:0] k1 = 32'd40, k5 = 32'hffffffff; assign o = k5[k1 +: 8] + 3; endmodule
module t_h4(input clk, input [7:0] a, output [15:0] o); wire [31:0] k1 = 32'd40, k5 = 32'hffffffff; assign o = k5[k1] + 3; endmodule
module t_h5(input clk, input [7:0] a, output [15:0] o); wire [6:0] k1 = 40, k5 = 7'h7f; assign o = k5[k1 +: 3] + 3; endmodule
module t_h6(input clk, input [7:0] a, output [15:0] o); parameter N = 40; wire [31:0] k5 = 32'hffffffff; assign o = k5[N +: 8] + 3; endmodule
module t_h7(input clk, input [7:0] a, output [15:0] o); parameter N = 28; wire [31:0] k5 = 32'hffffffff; assign o = k5[N +: 8] + 3; endmodule
module t_h8(input clk, input [7:0] a, output [15:0] o); parameter N = 28; wire [31:0] k5 = {24'hffffff, a}; assign o = k5[N +: 8] + 3; endmodule
module t_h9(input clk, input [7:0] a, output [15:0] o); parameter N = 28; assign o = {24'd0, a}[4 +: 4]; endmodule
module t_ha(input clk, input [7:0] a, output [15:0] o); parameter N = 28; localparam [31:0] K = 32'hffffffff; assign o = K[N +: 8] + a; endmodule
module t_hb(input clk, input [7:0] a, output [15:0] o); parameter N = 40; localparam [31:0] K = 32'hffffffff; assign o = K[N] + a; endmodule
module t_hc(input clk, input [7:0] a, output [15:0] o); wire [31:0] k1 = 0, k5 = 32'hffffffff; assign o = k5[k1 - 1 -: 4] + 3; endmodule
