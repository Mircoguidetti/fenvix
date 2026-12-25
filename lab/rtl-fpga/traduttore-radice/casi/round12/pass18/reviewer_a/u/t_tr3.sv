module t_tr3(input clk, input [7:0] a, output [7:0] o); wire [3:0] n = 12; wire [15:0] k = 16'hffff; logic [7:0] t; always_comb t = k[n +: 8] | 8'h01; assign o = {4'd0, t[3:0]}; endmodule
