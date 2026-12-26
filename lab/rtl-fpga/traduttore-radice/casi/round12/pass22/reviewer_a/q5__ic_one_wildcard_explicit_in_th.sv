// ic one wildcard, explicit in the block
package p; localparam X = 3; endpackage package q; localparam X = 5; endpackage
module t(input [7:0] a, output [7:0] g, h); import p::*; if (1) begin : b import q::X; assign g = X + a; end assign h = a + 5; endmodule
