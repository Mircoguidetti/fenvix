`define DUE reg [3:0] a; \
                   reg [3:0] t;
module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  if (1) begin : g reg [3:0] t; always @(posedge clk) t <= x; end `DUE
  always @(posedge clk) a <= x;
  always @(posedge clk) if (c) t <= 4'd4;
  assign o0 = t;
  assign o1 = g.t ^ a;
endmodule
