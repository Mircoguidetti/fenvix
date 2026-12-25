module t_li5(input clk, input [7:0] a, output [7:0] o); wire [3:0] k = 4'hf; assign o = k[4] + 1; endmodule
