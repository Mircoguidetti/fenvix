module a18_isunknown(input clk, input [3:0] a, output reg [2:0] q);
always @(posedge clk) q <= {$isunknown(a), $onehot(a), $onehot0(a)};
endmodule
