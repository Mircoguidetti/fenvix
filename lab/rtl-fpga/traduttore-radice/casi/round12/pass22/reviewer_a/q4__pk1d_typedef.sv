// pk1d typedef
package p; typedef logic [3:0] t_t; endpackage package q; typedef logic [5:0] t_t; endpackage
module t(input [7:0] a, output [7:0] g, h); import p::*; import q::t_t; t_t x; assign x = a; assign g = x; assign h = a[5:0]; endmodule
