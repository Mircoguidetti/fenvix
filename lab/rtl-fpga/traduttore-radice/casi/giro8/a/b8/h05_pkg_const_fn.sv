package p; function automatic int f(input int x); logic s; if (!s) return x + 1; else return x; endfunction endpackage
module h05_pkg_const_fn(input clk, input [2:0] a, output reg [7:0] q); always_ff @(posedge clk) q <= a + p::f(3); endmodule
