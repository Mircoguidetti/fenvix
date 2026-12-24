module local_array(input clk, input [7:0] d, input [2:0] a, output reg [7:0] y, output [7:0] z);
  function automatic [7:0] f(input [7:0] x, input [2:0] k); logic [7:0] t [5]; for (int i = 0; i < 5; i++) t[i] = x + i; return t[k]; endfunction
  function automatic [7:0] g(input [7:0] x); logic [7:0] t [2]; t[0] = x; if (x[0]) t[1] = 3; else t[1] = x; return t[x[1]]; endfunction
  always_ff @(posedge clk) y <= f(d, a); assign z = g(d);
endmodule
