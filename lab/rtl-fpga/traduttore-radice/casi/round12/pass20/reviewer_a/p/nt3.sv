module u(input [7:0] x, input [7:0] k = 5, output [7:0] y); assign y = x; wire [7:0] z = x + k; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u i(.x(a), .y(), .k()); assign o = i.z; assign e = 8'(a + 5);
endmodule
