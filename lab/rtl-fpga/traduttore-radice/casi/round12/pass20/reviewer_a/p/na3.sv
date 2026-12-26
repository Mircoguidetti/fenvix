module u(x, y); input [7:0] x; output [7:0] y; reg signed [7:0] y; always @* y = x; wire [31:0] z = y; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [7:0] y; u i(a, y); assign o = i.z; assign e = {{24{a[7]}}, a};
endmodule
