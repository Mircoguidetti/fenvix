module u #(parameter A = 1, localparam B = A * 2, parameter C = B)(input [7:0] x, output [31:0] y); assign y = x + C - A; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u #(3) i(a, o); assign e = a + 3;
endmodule
