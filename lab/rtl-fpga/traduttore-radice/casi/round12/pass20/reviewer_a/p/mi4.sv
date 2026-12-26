module u(input [7:0] x, input [1:0] k, output [7:0] y); assign y = x + k; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [7:0] y [0:2]; wire [1:0] k [2:0]; assign k[0] = 0; assign k[1] = 1; assign k[2] = 2; u n[2:0](.x(a), .k(k), .y(y)); assign o = {y[2], y[1], y[0]}; assign e = {a, 8'(a + 1), 8'(a + 2)};
endmodule
