// Two elaborated versions of a sub-module with different instances: the wrapper cannot copy the instance tree (one
// placeholder for each module name) and the report says so; a bench without binds into it gives the same lines.
module sv_leaf(input clk, input [7:0] a, output reg [7:0] y);
  initial y = 0;
  always @(posedge clk) y <= a;
endmodule
module sv_mid #(parameter G = 0) (input clk, input [7:0] a);
  if (G) begin : two
    wire [7:0] t;
    sv_leaf u1(.clk(clk), .a(a), .y(t));
    sv_leaf u2(.clk(clk), .a(t), .y());
  end else begin : one
    sv_leaf u1(.clk(clk), .a(a), .y());
  end
endmodule
module sv(input clk, input [7:0] d, output reg [7:0] q);
  sv_mid #(.G(0)) m0(.clk(clk), .a(d));
  sv_mid #(.G(1)) m1(.clk(clk), .a(d));
  initial q = 0;
  always @(posedge clk) q <= q + d;
endmodule
