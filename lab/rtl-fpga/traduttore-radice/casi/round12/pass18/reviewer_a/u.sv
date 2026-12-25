module t_tr1(input clk, input [7:0] a, output [3:0] o); wire [4:0] n = 26; wire [31:0] k = 32'hffffffff; assign o = k[n +: 8] + 4'd3; endmodule
module t_tr2(input clk, input [7:0] a, output [3:0] o); wire [4:0] n = 26; wire [31:0] k = 32'hffffffff; assign o = k[n +: 8] + a; endmodule
module t_tr3(input clk, input [7:0] a, output [7:0] o); wire [3:0] n = 12; wire [15:0] k = 16'hffff; logic [7:0] t; always_comb t = k[n +: 8] | 8'h01; assign o = {4'd0, t[3:0]}; endmodule
module t_tr4(input clk, input [7:0] a, output logic [3:0] o); wire [3:0] n = 12; wire [15:0] k = 16'hffff; always_ff @(posedge clk) if (a[0]) o <= k[n +: 8] + 1; endmodule
module t_tr5(input clk, input [7:0] a, output [3:0] o); wire [5:0] n = 60; wire [63:0] k = '1; assign o = k[n +: 8] + 4'd3; endmodule
module t_li1(input clk, input [7:0] a, output [7:0] o); wire [15:0] k = 16'hffff; assign o = k[12 +: 8] + 1; endmodule
module t_li2(input clk, input [7:0] a, output [7:0] o); wire [15:0] k = 16'hffff; assign o = k[12 +: 8] ^ a; endmodule
module t_li3(input clk, input [7:0] a, output [7:0] o [4]); wire [15:0] k = 16'hf731; for (genvar i = 0; i < 4; i++) assign o[i] = k[i*4 +: 8] + 1; endmodule
module t_li4(input clk, input [7:0] a, output logic [4:0] o); wire [3:0] k = 4'hf; always_comb for (int i = 0; i < 4; i++) o[i] = k[i] ^ k[i+1]; assign o[4] = 0; endmodule
module t_li5(input clk, input [7:0] a, output [7:0] o); wire [3:0] k = 4'hf; assign o = k[4] + 1; endmodule
module t_li6(input clk, input [7:0] a, output [7:0] o [4]); wire [3:0] k = 4'hf; for (genvar i = 0; i < 4; i++) assign o[i] = k[i+1] + 8'd1; endmodule
module t_li7(input clk, input [7:0] a, output [7:0] o); localparam [15:0] k = 16'hffff; assign o = k[12 +: 8] + 1; endmodule
