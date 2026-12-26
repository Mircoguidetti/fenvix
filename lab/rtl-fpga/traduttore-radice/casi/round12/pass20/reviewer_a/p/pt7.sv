module u #(parameter P = 3'd1)(output [31:0] y); assign y = {P + 3'd1}; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u #(3'd7) i(o); assign e = 0;
endmodule
