//# s10
package p; localparam W = 4; endpackage
package q; localparam W = 6; endpackage
module t import p::*; (input clk, input [15:0] a, output [31:0] o); import q::W; assign o = a + W; endmodule
