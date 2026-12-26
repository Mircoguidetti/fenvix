//# s9
package p; localparam W = 4; endpackage
package q; localparam W = 6; endpackage
module t (input clk, input [15:0] a, output [31:0] o); import p::*; generate if (1) begin: g import q::*; wire [15:0] x = a + W; assign o[15:0] = x; end endgenerate assign o[31:16] = W; endmodule
