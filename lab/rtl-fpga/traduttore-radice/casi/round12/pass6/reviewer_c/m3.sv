module m3(input clk, input en, input [3:0] a, output [3:0] o, output reg [3:0] p);
  logic [3:0] y;
  function [3:0] f(input [3:0] x); reg [3:0] t; begin t = y + x; f = t; end endfunction
  always @* begin : b logic [3:0] t; t = f(a); if (en) y = a; p = b.t[0] ? 1 : 2; end
  assign o = b.t; 
endmodule
