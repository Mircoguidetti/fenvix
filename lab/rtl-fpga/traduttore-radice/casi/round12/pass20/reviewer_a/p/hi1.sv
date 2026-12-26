module u(input [7:0] x); wire [7:0] z; wire [7:0] y = x ^ z; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u i(a); assign i.z = b; assign o = i.y; assign e = 8'(a ^ b);
endmodule
