// sc5 module level use before a declaration, with package wildcard
package p; localparam X = 3; endpackage
module t(input [7:0] a, output [7:0] g, h); import p::*; if (1) begin : b wire [7:0] y = a + X; localparam X = 4; assign g = y + X; end assign h = a + 7; endmodule
