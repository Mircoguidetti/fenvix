module m5(input clk, input [7:0] a, b, output logic [7:0] o);
  function automatic logic [7:0] f(input [7:0] x, y); logic [3:0] t; t = 9; t = t + 1; return x + y[t +: 2]; endfunction
  always_ff @(posedge clk) o <= f(a, b);
endmodule
