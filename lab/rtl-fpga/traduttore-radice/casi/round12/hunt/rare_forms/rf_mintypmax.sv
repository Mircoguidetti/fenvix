module rf_mintypmax(input clk, input [3:0] a, output [3:0] q); parameter P = (1:2:3); assign q = a + P; endmodule
