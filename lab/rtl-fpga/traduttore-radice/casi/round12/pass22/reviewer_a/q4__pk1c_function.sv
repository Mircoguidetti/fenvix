// pk1c function
package p; function automatic [7:0] f(input [7:0] x); return x + 3; endfunction endpackage package q; function automatic [7:0] f(input [7:0] x); return x + 5; endfunction endpackage
module t(input [7:0] a, output [7:0] g, h); import p::*; import q::f; assign g = f(a); assign h = a + 5; endmodule
