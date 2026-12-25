module t_tr5(input clk, input [7:0] a, output [3:0] o); wire [5:0] n = 60; wire [63:0] k = '1; assign o = k[n +: 8] + 4'd3; endmodule
