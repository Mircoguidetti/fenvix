module u(input [15:0] x, output [31:0] y); assign y = x; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u u(.x(s + q), .y(o)); wire [15:0] z = s + q; assign e = z;
endmodule
