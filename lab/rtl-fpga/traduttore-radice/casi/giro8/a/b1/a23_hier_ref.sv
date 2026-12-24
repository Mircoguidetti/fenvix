module c(input clk, input [3:0] d); reg [3:0] r; always @(posedge clk) r <= r + d; endmodule
module a23_hier_ref(input clk, input [3:0] d, output reg [3:0] q);
c u(clk, d); always @(posedge clk) q <= u.r ^ d;
endmodule
