module u #(parameter logic [7:0] P [3] = '{0, 0, 0})(input [1:0] x, output [31:0] y); assign y = P[x]; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u #(.P('{8'd1, 8'd2, 8'd3})) i(a[1:0], o); assign e = a[1:0] == 0 ? 1 : a[1:0] == 1 ? 2 : a[1:0] == 2 ? 3 : o;
endmodule
