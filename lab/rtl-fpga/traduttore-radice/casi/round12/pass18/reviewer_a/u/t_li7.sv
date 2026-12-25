module t_li7(input clk, input [7:0] a, output [7:0] o); localparam [15:0] k = 16'hffff; assign o = k[12 +: 8] + 1; endmodule
