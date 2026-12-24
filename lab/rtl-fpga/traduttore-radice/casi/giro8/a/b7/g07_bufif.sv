module g07_bufif(input clk, input oe, input a, output reg q); wire w; bufif1 (w, a, oe); always @(posedge clk) q <= w; endmodule
