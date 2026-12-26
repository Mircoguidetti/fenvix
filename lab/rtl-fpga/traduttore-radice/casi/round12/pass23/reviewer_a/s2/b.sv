//# b
package p; localparam W = 4; endpackage
package q; localparam W = 6; endpackage
package r; import q::*; import p::*; localparam X = q::W; localparam Y = W; endpackage
module t (input clk, input [15:0] a, output [31:0] o); import p::*; assign o = a + W + r::X; endmodule
