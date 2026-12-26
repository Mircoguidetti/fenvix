package p; localparam X=1; endpackage package q; localparam X=2; endpackage
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
if (1) begin: G import q::X; if (1) begin: H import p::*; assign y=X; end end assign r=1;

endmodule
