module z(input clk, output reg q); always @(posedge clk) q <= ~q; endmodule
