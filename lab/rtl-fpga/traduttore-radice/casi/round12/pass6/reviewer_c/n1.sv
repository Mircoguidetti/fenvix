module n1(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] m[2]; logic [7:0] g;
  function automatic [7:0] f(input [7:0] x); f = x ^ 8'h55; g = g + 1; endfunction
  function automatic [7:0] h(input [7:0] x); if (x[0]) h = 1; else h = x; endfunction
  always_comb begin g = a; m = '{f(a) + g, f(b) + g}; y = m[a[0]]; z = g; end
endmodule
