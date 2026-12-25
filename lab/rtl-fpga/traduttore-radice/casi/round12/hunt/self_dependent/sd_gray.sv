module sd_gray(input clk, input [15:0] g, output [15:0] b); assign b = g ^ {1'b0, b[15:1]}; endmodule
