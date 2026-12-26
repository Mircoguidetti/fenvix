package p; typedef enum logic [1:0] {A,B} e; endpackage package q; typedef enum logic [1:0] {B,A} e; endpackage
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
import p::*; import q::A; assign y=A; assign r=1;

endmodule
