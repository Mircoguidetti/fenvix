module a13_cmp_wide(input clk, input signed [99:0] a, input signed [70:0] b, input [99:0] c, output reg [5:0] q);
always @(posedge clk) q <= {a < b, a >= b, a < c, c <= $unsigned(b), a == b, (a >>> 30) > (b >>> 1)};
endmodule
