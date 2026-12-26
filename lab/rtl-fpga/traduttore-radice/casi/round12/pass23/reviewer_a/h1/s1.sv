//# s1
package p; localparam W = 4; endpackage
module t import p::*; (input clk, input [15:0] a, output [W-1:0] o, output [15:0] q); localparam W = 8; wire [W-1:0] x = a; assign o = x; assign q = {x, 8'h1}; endmodule
