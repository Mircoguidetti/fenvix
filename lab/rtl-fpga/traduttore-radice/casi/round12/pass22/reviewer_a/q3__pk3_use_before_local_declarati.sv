// pk3 use before local declaration
package p; localparam X = 3; endpackage
module t(input [7:0] a, output [7:0] g, h); import p::*; if (1) begin : b localparam Z = X; localparam X = 4; assign g = Z + X + a; end assign h = a + 7; endmodule
