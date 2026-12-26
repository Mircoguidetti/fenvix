module u(input [7:0] x, input [1:0] k, output [7:0] y); assign y = x + k; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [2:0][7:0] y; u n[2:0](.x(a), .k({2'd2, 2'd1, 2'd0}), .y(y)); assign o = y; assign e = {8'(a + 2), 8'(a + 1), a};
endmodule
