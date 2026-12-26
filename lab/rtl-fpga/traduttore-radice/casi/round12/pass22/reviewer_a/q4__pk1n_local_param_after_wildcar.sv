// pk1n local param after wildcard
package p; localparam X = 3; endpackage 
module t(input [7:0] a, output [7:0] g, h); import p::*; localparam X = 7; assign g = X + a; assign h = a + 7; endmodule
