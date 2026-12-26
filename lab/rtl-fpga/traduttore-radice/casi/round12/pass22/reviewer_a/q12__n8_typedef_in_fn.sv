// n8 typedef in fn
package p; typedef logic [3:0] T; function automatic logic [7:0] f(input logic [7:0] x); T t; t = x; return t; endfunction endpackage
module t(input [7:0] a, output logic [7:0] g, h); typedef logic [6:0] T; T x; assign x = a; assign g = p::f(a) + x; assign h = a[3:0] + a[6:0]; endmodule
