//# d
package p; localparam W = 4; endpackage
module t (input clk, input [15:0] a, output [31:0] o); wire W = a[0]; if (1) begin: g import p::*; assign o = W; end endmodule
