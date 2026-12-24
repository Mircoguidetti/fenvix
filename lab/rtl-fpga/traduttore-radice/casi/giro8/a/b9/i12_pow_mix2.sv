module i12_pow_mix2(input clk, input signed [3:0] a, input [2:0] b, output reg signed [15:0] q, r, s); always @(posedge clk) begin q <= a ** 2; r <= 2 ** b + a; s <= a ** 3 >>> 1; end endmodule
