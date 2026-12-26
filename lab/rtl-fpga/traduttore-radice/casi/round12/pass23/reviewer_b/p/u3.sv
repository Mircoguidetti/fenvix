package p; localparam E1=2; endpackage
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
import p::*; if(1) begin: G assign y=E1; typedef enum logic [2:0] {E1=7,B=1} e; end assign r=2;

endmodule
