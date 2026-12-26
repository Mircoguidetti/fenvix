// i3 same object both ways via re-export
package a_pkg; localparam int N = 4; endpackage
package b_pkg; export a_pkg::N; import a_pkg::*; localparam int M = N; endpackage
module t import a_pkg::*, b_pkg::*; (input [7:0] a, output [7:0] g, h); import b_pkg::N; assign g = a + N + M; assign h = a + 8; endmodule
