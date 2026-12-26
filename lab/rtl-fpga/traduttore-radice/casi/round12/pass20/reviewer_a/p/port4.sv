module u(input signed [7:0] x, output signed [7:0] y); assign y = x; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u u(.x(a), .y(o[15:0])); assign o[31:16] = 0; wire signed [7:0] z = a; wire [15:0] v = z; assign e = v;
endmodule
