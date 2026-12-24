module g06_pullup(input clk, input oe, input a, output reg q); wire w; pullup (w); assign w = oe ? a : 1'bz; always @(posedge clk) q <= w; endmodule
