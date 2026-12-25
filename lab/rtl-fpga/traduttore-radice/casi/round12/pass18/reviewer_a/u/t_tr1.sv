module t_tr1(input clk, input [7:0] a, output [3:0] o); wire [4:0] n = 26; wire [31:0] k = 32'hffffffff; assign o = k[n +: 8] + 4'd3; endmodule
