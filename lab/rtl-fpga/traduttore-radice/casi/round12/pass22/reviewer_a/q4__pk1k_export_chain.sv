// pk1k export chain
package p; localparam X = 3; endpackage package q; import p::*; export p::*; localparam Y = X + 1; endpackage
module t(input [7:0] a, output [7:0] g, h); import q::*; assign g = X + Y + a; assign h = a + 7; endmodule
