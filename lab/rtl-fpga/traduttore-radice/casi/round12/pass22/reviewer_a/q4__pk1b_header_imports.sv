// pk1b header imports
package p; localparam X = 3; endpackage package q; localparam X = 5; endpackage
module t import p::*, q::X;(input [7:0] a, output [7:0] g, h);  assign g = X + a; assign h = a + 5; endmodule
