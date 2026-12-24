module k10_cmp_concat(input clk, input signed [3:0] a, b, output reg [3:0] q); always @(posedge clk) q <= {{a} < b, a < $signed({b}), a < b[3:0], a[3:0] < 0}; endmodule
