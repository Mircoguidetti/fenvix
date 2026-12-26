// pk1l nonexported chain
package p; localparam X = 3; endpackage package q; import p::*; localparam Y = X + 1; endpackage
localparam X = 9;
module t(input [7:0] a, output [7:0] g, h); import q::*; assign g = X + Y + a; assign h = a + 13; endmodule
