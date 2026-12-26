// pk1a swapped order
package p; localparam X = 3; endpackage package q; localparam X = 5; endpackage
module t(input [7:0] a, output [7:0] g, h); import q::X; import p::*; assign g = X + a; assign h = a + 5; endmodule
