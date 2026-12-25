module f_default_args(input clk, input [7:0] a, output [7:0] o, p);
  function automatic [7:0] f(input [7:0] x, input [7:0] y = 8'd3, input logic s = 1); return s ? x + y : x - y; endfunction
  assign o = f(a) ^ f(a, , 0); assign p = f(.y(a), .x(8'd9));
endmodule
