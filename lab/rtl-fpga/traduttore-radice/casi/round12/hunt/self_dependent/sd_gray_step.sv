module sd_gray_step(input clk, input [31:0] g, output [31:0] b); assign b = g ^ (b >> 5) ^ {7'b0, b[31:7]}; endmodule
