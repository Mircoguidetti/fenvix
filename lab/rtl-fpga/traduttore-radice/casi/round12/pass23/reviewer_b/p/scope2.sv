package p; localparam X=1; localparam Y=5; endpackage package q; localparam X=2; endpackage
import p::*;
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
import q::X; assign y=X+Y; assign r=7;

endmodule
