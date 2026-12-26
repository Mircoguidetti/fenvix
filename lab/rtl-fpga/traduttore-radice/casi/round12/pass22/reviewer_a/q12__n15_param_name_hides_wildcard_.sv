// n15 param name hides wildcard function
package p; function automatic [7:0] inc(input [7:0] x); return x + 1; endfunction endpackage
module t(input [7:0] a, output logic [7:0] g, h); import p::*; function automatic [7:0] inc(input [7:0] x); return x + 2; endfunction assign g = inc(a); assign h = a + 2; endmodule
