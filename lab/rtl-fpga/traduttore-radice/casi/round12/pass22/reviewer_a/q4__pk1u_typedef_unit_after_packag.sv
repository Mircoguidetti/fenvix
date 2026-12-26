// pk1u typedef unit after package import
package p; typedef logic [3:0] w_t; endpackage
typedef logic [6:0] w_t;
module t(input [7:0] a, output logic [7:0] g, h); import p::*; w_t x; assign x = a; assign g = x; assign h = a[3:0]; endmodule
