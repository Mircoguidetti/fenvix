// i5 multi-file like: unit wildcard + explicit in header
package a_pkg; localparam int N = 4; endpackage
package b_pkg; localparam int N = 6; endpackage
import a_pkg::*;
module t import b_pkg::N; (input [7:0] a, output [7:0] g, h); assign g = a + N; assign h = a + 6; endmodule
