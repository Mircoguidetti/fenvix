module c(input ck, input [3:0] d, output reg [3:0] q); wire n = ~ck; always @(posedge n) q <= d; endmodule
module b11_ndf_clk_child_inv(input clk, input [3:0] d, output [3:0] q, output [3:0] r);
wire k = ~clk; c u(k, d, q); c v(clk, q, r);
endmodule
