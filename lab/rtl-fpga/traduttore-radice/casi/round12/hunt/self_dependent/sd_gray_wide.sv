module sd_gray_wide(input clk, input [79:0] g, output [79:0] b); assign b = g ^ (b >> 1); endmodule
