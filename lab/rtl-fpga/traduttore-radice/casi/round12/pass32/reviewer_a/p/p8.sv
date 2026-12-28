// p8 guard on a sum that wraps
module t(input clk, input [6:0] i, input [99:0] f, output q); wire [6:0] k = i + 7'd3; assign q = k < 100 && f[i]; endmodule
