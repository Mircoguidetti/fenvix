module top(input x, input [7:0] d, output [7:0] q);
  function [7:0] f(input x, input [7:0] d); reg [7:0] t; begin if (x) t = d; f = t; end endfunction
  assign q = f(x, d);
endmodule
