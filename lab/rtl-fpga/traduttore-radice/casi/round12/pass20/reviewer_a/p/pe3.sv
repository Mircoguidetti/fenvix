module u(input .p(x), output [31:0] y); wire [3:0] x; assign y = x; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u i(.p(a), .y(o)); assign e = a[3:0];
endmodule
