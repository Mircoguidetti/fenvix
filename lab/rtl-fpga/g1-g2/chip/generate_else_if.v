// round 30: generate if / else if (a block without a scope of its own) and a named block, for the copy of the instance tree
module leaf(input clk); endmodule
module ei #(parameter A = 0, parameter B = 1) (input clk, input [7:0] d, output reg [7:0] q);
  if (A) begin
    leaf u_a(.clk(clk));
  end else if (B) begin
    leaf u_b(.clk(clk));
  end else begin
    leaf u_c(.clk(clk));
  end
  if (B) begin : nb
    leaf u_n(.clk(clk));
  end
  initial q = 0;
  always @(posedge clk) q <= d;
endmodule
