//# s8
package p; localparam W = 4; endpackage
package q; import p::*; export p::*; localparam V = W + 1; endpackage
package r; import p::W; localparam X = W + 3; endpackage
module t (input clk, input [15:0] a, output [31:0] o); import q::*; import r::*; assign o = a + V + X + q::W; endmodule
