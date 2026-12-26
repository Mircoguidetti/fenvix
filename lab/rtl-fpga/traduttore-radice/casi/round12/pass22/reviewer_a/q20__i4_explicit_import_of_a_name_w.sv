// i4 explicit import of a name which local package wildcard var is different kind
package a_pkg; typedef logic [3:0] w_t; endpackage
package b_pkg; localparam int w_t = 6; endpackage
module t import a_pkg::*; (input [7:0] a, output [7:0] g, h); import b_pkg::w_t; assign g = a + w_t; assign h = a + 6; endmodule
