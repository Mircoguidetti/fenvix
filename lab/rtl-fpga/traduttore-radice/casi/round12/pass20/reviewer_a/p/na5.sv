module u(x, y); input [7:0] x; output [7:0] y; reg signed [7:0] y; always @* y = x; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [15:0] y; u i(a, y); assign o = y; assign e = {16'b0, {8{a[7]}}, a};
endmodule
