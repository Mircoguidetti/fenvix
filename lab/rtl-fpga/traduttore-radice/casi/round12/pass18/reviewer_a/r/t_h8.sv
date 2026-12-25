module t_h8(input clk, input [7:0] a, output [15:0] o); parameter N = 28; wire [31:0] k5 = {24'hffffff, a}; assign o = k5[N +: 8] + 3; endmodule
