module t(input clk, input [3:0] lo, hi, output reg [16:1] q); always @(posedge clk) q[(lo + hi) / 4'd2] <= ~q[(lo + hi) / 4'd2]; endmodule
