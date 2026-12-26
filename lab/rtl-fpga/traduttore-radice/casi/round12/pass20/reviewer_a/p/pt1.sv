module u #(parameter type T = logic)(input T x, output [31:0] y); wire signed [31:0] z = x; assign y = z; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u #(.T(logic signed [7:0])) i(s, o); assign e = {{24{s[7]}}, s};
endmodule
