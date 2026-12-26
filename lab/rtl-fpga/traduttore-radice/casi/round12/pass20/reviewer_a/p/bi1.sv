module v(input [7:0] p, output [7:0] r); assign r = p + 1; endmodule module u(input [7:0] x, output [7:0] y); wire [7:0] z; assign y = z; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u i(a, o[7:0]); assign o[31:8] = 0; assign e = a + 1; bind u v vi(.p(x), .r(z));
endmodule
