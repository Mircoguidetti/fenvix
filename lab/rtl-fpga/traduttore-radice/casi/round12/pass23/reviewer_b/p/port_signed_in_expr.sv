module s2(input [15:0] x, output [15:0] z); assign z=x; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [15:0] q, q2; s2 u(sa+sb, q); s2 u2(a+b, q2); wire signed [15:0] A=sa,B=sb;
assign y={q,q2}; wire [15:0] e=A+B, e2={8'b0,a}+{8'b0,b}; assign r={e,e2};

endmodule
