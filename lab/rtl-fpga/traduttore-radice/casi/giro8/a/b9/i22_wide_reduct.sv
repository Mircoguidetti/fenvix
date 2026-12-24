module i22_wide_reduct(input clk, input [99:0] a, input [3:0] s, output reg [5:0] q); wire [99:0] m = a >> (s * 7); always @(posedge clk) q <= {&m[2:0], |m, ^m, ~&m[3:1], ~|(m >> 90), ~^m}; endmodule
