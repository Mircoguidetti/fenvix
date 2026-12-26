// id wildcard inside of a package
package p; localparam X = 3; endpackage package q; localparam X = 5; endpackage package r; import p::*; import q::X; localparam Y = X; endpackage
module t(input [7:0] a, output [7:0] g, h); assign g = r::Y + a; assign h = a + 5; endmodule
