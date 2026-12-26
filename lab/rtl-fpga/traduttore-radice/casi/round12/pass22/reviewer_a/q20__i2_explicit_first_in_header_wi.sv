// i2 explicit first in header, wildcard in body: ok
package a_pkg; localparam int N = 4; endpackage
package b_pkg; localparam int N = 6; endpackage
module t import b_pkg::N; (input [7:0] a, output [7:0] g, h); import a_pkg::*; assign g = a + N; assign h = a + 6; endmodule
