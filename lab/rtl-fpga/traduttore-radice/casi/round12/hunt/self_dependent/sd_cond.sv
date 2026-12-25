module sd_cond(input clk, input c, input [7:0] a, output [15:0] y); wire [15:0] x; assign x = c ? {x[7:0], a} : {a, x[15:8]}; assign y = x; endmodule
