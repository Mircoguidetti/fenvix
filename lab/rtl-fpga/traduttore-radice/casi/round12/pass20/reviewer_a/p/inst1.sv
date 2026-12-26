module u(input [3:0] x, input c, output [3:0] y); assign y = x ^ {4{c}}; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
u v[3:0](.x(w[15:0]), .c(c), .y(o[15:0])); assign o[31:16] = 0; assign e = {16'b0, w[15:0] ^ {16{c}}};
endmodule
