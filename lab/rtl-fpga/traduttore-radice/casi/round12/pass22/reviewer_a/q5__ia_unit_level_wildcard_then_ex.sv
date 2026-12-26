// ia unit level: wildcard then explicit
package p; localparam X = 3; endpackage package q; localparam X = 5; endpackage
import p::*; import q::X;
module t(input [7:0] a, output [7:0] g, h);  assign g = X + a; assign h = a + 5; endmodule
