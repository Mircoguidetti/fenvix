module u #(parameter K = 2)(input [7:0] x, output [7:0] y); assign y = x + K; endmodule
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [7:0] y [3]; for (genvar i = 0; i < 3; i++) u #(i) n(.x(a), .y(y[i])); assign o = {y[2], y[1], y[0]}; assign e = {8'(a + 2), 8'(a + 1), a};
endmodule
