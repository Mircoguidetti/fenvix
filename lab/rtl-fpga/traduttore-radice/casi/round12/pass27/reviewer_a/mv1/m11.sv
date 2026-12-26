module m11(input clk, input [70:0] a, b, output logic [79:0] o);
  function automatic logic [7:0] f(input [70:0] y); logic [6:0] t; t = 60; t = t + 8; return y[t +: 8]; endfunction
  assign o = a + f(b);
endmodule
