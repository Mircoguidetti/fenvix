//# s11
package p; localparam W = 4; endpackage
import p::*;
module t (input clk, input [15:0] a, output [31:0] o); assign o = a + W; 
localparam W = 9; assign o[31:0] = 0; endmodule
