module u(input [7:0] x, output [31:0] y); assign y = x ^ t.top_w; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u i(a, o); assign e = 8'(a ^ b); wire [7:0] top_w = b;
endmodule
