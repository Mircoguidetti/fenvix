module s(input signed [7:0] x, output signed [7:0] z); assign z=x; endmodule
module s2(input [15:0] x, output [15:0] z); assign z=x; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [15:0] q, q2; s u(sa, q); s2 u2(sa, q2);
assign y={q,q2}; assign r={{8{sa[7]}},sa,{8{sa[7]}},sa};

endmodule
