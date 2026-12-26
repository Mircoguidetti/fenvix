module u #(parameter [3:0][7:0] P = 0)(input [1:0] x, output [31:0] y); assign y = P[x]; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u #(.P(24'h010203)) i(a[1:0], o); assign e = 3 - a[1:0];
endmodule
