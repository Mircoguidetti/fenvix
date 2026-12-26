module u(input [7:0] x, output [31:0] y); assign y = x; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u u(.x(a[3:0] + b[3:0]), .y(o)); assign e = a[3:0] + b[3:0];
endmodule
