module q(input clk, input c, input [3:0] x, output reg [3:0] o0, output [3:0] o1);
  timeunit 1ns;
  reg [3:0] p = 4'd0;
  always @(posedge clk) begin o0 <= x; p <= p + x; end
  assign o1 = p;
endmodule
