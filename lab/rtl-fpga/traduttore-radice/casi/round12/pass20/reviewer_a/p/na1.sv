module u(x, y); input signed [7:0] x; output [31:0] y; wire [7:0] x; reg signed [31:0] y; always @* y = x; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u i(a, o); assign e = {{24{a[7]}}, a};
endmodule
