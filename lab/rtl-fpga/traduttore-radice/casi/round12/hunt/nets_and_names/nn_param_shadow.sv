package pk; parameter W = 5; function automatic logic [W-1:0] f(input logic [W-1:0] x); return x + W; endfunction endpackage
module nn_param_shadow import pk::*; #(parameter W = 3)(input clk, input [7:0] a, output [7:0] q, r); assign q = f(a[W-1:0]); assign r = pk::f(a[pk::W-1:0]) + W; endmodule
