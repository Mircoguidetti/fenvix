module u(x[3:0], x[7:4], y); input [7:0] x; output [31:0] y; assign y = x; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u i(a[3:0], a[7:4], o); assign e = {a[7:4], a[3:0]};
endmodule
