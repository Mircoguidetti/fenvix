module g1(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] m[2]; logic [7:0] g;
  function automatic [7:0] inc(input [7:0] x); g = g + 1; inc = x; endfunction
  function automatic [7:0] rd(input [7:0] x); rd = x ^ g; endfunction
  always_comb begin g = a; m = '{inc(b), rd(b)}; y = m[0]; z = m[1]; end
endmodule
