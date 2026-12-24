module u2(input clk, input [3:0] a, input c, output [3:0] y);
  function [3:0] f(input [3:0] a, input c); logic [3:0] s; begin if (c) s = a; f = s; s = ~a; end endfunction
  assign y = f(a, c);
endmodule
