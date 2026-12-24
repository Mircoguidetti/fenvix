module h5(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] m[2]; logic [7:0] g;
  function automatic [7:0] f(input [7:0] x); g = g ^ {x[6:0], g[7]}; f = g; endfunction
  always_comb begin g = a; m = '{f(a) - f(b), {f(b)[3:0], f(a)[3:0]}}; y = m[0]; z = m[1]; end
endmodule
