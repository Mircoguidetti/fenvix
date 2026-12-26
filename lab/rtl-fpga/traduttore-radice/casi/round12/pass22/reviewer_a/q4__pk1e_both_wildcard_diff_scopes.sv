// pk1e both wildcard diff scopes: outer wildcard at unit, module wildcard
package p; localparam X = 3; endpackage package q; localparam X = 5; endpackage
import p::*;
module t(input [7:0] a, output [7:0] g, h); import q::*; assign g = X + a; assign h = a + 5; endmodule
