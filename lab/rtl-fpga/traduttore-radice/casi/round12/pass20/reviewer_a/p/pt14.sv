module u #(parameter P = 0)(output [31:0] y); assign y = &P[7:4] && P > -1; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u #(.P(8'hf0)) i(o); assign e = 1;
endmodule
