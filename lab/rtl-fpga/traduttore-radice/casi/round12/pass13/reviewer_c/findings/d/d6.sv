module d6(input clk, input [3:0] a, b, output [3:0] y);
  function [3:0] f(input [3:0] x); f = x + b; endfunction
  assign y = f(a);
endmodule
