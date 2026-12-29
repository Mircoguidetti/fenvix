module t(input clk, input a, input [3:0] d, output reg [3:0] q, r); initial begin q = 7; r = q + 1; end always @(posedge clk iff a) q <= d; always @(negedge clk) if (!a) r <= q; endmodule
