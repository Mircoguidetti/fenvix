// pk1g unit local and wildcard
package p; localparam X = 3; endpackage 
localparam X = 7;
module t(input [7:0] a, output [7:0] g, h); import p::*; assign g = X + a; assign h = a + 3; endmodule
