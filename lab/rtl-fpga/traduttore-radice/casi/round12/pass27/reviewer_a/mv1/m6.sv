module m6(input clk, input [7:0] a, b, output logic [7:0] o);
  function automatic logic [7:0] f(input [7:0] x, y); logic [3:0] t; t = 0; for (int i = 0; i < 2; i++) t = t * 2; return x + (y / t); endfunction
  assign o = f(a, b);
endmodule
