module a2(clk, d, s, q, z); input clk; input signed [7:0] d; input [2:0] s; output [7:0] q; output [15:0] z; reg signed [7:0] q; wire signed [15:0] z; parameter P = 3; 
 `define X(a) ((a) >>> 1)
 a2s #(4) u(clk, d, z[7:0]); defparam v.K = 9; a2s v(.c(clk), .i(d >>> s), .o(z[15:8])); always @(posedge clk) begin : bl integer k; q = 0; for (k = 0; k < 8; k = k + 1) begin : in if (k == s) disable bl; q[k] = d[k] ^ `X(d) ; end end endmodule
module a2s(c, i, o); parameter K = 2; input c; input signed [3:0] i; output [7:0] o; reg [7:0] o; always @(posedge c) o <= i * K; endmodule
