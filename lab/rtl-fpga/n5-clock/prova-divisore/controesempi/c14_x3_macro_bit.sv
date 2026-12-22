`define DUE reg [3:0] a = 0; \
                                                                                     bit [3:0] t;
module q(input clk, input c, input [3:0] x, output [3:0] o0, output [3:0] o1);
  if (1) begin : g reg [3:0] t = 0; reg [3:0] u = 0; always @(posedge clk) begin t <= x; u <= (t); end end `DUE
  always_ff @(posedge clk) a <= x;
  always_ff @(posedge clk) if (c) t <= 4'd4;
  assign o0 = t;
  assign o1 = g.u ^ a;
endmodule
