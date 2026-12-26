module m1(input clk, input [7:0] a, b, output [7:0] o);
  function automatic logic [7:0] f(input [7:0] x, y); logic [3:0] t; t = 3; t = t - 3; return x + (y % t); endfunction
  assign o = f(a, b);
endmodule
