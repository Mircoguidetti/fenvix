module top2 #(parameter N=3)(input [7:0] a, output [7:0] o); if (N==0) assign o=a; else begin wire [7:0] t; top2 #(N-1) u(a,t); leafx l(t,o); end endmodule module leafx(input [7:0] x, output [7:0] z); assign z=x*3; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
top2 u(a,y[7:0]); assign y[63:8]=0; assign r=8'(a*27);

endmodule
