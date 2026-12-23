module q #(parameter P=1)(input clk, input we, input [7:0] a, output [7:0] o, output reg [7:0] z);
  function [7:0] f(input [7:0] x); f = x * 3; endfunction reg [7:0] h; initial h = f(7);
  always @(posedge clk) begin if (we) h <= a; z <= a; end
  assign o = h;
endmodule
