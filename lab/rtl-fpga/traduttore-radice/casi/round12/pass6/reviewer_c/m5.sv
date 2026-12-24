module m5(input clk, input en, input [3:0] a, output [3:0] o, output reg [3:0] p);
  logic [3:0] y;
  always_ff @(posedge clk) begin : b logic [3:0] t; t = y; if (en) y = a; t = t + 1; end
  assign o = b.t; always @(posedge clk) p <= b.t; 
endmodule
