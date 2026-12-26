// ih three
package p; localparam X = 3; endpackage package q; localparam X = 5; endpackage package r; localparam X = 6; endpackage
module t(input [7:0] a, output [7:0] g, h); import p::*; import q::X; import r::*; assign g = X + a; assign h = a + 5; endmodule
