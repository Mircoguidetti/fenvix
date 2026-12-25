// round 35 (HIGH, API specialist): generate blocks \g[0] and \g[2] beside a block g
module nb_ff(input C, input D, output reg Q); initial Q = 0; always @(posedge C) Q <= D; endmodule
module nmb(input clk, input d, output reg [1:0] q);
  wire a, b;
  generate if (1) begin : \g[0] nb_ff r(clk, d, a); end
  if (1) begin : \g[2] nb_ff r(clk, a, b); end
  if (1) begin : g nb_ff r(clk, a, ); end endgenerate
  initial q = 0; always @(posedge clk) q <= {a, b};
endmodule
