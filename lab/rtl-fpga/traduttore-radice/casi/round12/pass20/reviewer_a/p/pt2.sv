module u #(parameter type T = logic)(input T x, output [31:0] y); assign y = $bits(T) + x; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u #(.T(logic [3:0])) i(a, o); assign e = 4 + a[3:0];
endmodule
