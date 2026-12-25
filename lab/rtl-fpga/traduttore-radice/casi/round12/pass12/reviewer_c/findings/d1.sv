module d1(input clk, input [7:0] a, b, output logic [7:0] y);
  function automatic [7:0] f(input [7:0] p, q); f = p / q; endfunction
  always_comb y = f(a, a) + f(a, b);
endmodule
