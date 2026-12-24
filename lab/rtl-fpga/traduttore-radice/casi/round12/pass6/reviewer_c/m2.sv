module m2(input clk, input en, input [3:0] a, output [3:0] o, output reg [3:0] p);
  logic [3:0] y;
  always @* begin : b logic [3:0] t; t = y + 1; if (en) y = a; end
  assign o = b.t; always @(posedge clk) p <= y ^ b.t;
endmodule
