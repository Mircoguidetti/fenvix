module local_kept(input clk, input [7:0] d, input [7:0] a, output reg [7:0] y, output [7:0] z, output reg [7:0] w);
  function automatic [7:0] f(input [7:0] x, input [7:0] k); /* verilator no_inline_task */ logic [7:0] t [5]; for (int i = 0; i < 5; i++) t[i] = x + i; return t[k]; endfunction
  function automatic [7:0] g(input [7:0] x); /* verilator no_inline_task */ logic [7:0] t [4]; t[0] = x; if (x[0]) t[1] = 3; return t[x[1:0]]; endfunction
  function automatic [7:0] h(input [7:0] x); /* verilator no_inline_task */ logic [7:0] t; if (x[0]) t[3:0] = x[7:4]; return t; endfunction
  always_ff @(posedge clk) begin y <= f(d, a); w <= h(d); end assign z = g(d);
endmodule
