package pk; parameter N = 3; typedef logic signed [N:0] s_t; function automatic s_t neg(s_t x); return -x; endfunction typedef enum bit [1:0] {R, G, B2} col; endpackage
module leaf import pk::*; #(parameter s_t K = 2, parameter col C = G) (input s_t a, output s_t y [2], output col c); assign y = '{neg(a) * K, a - K}; assign c = C; endmodule
module t(input clk, input signed [3:0] a, output logic signed [7:0] q, output [1:0] c0, c1);
import pk::*; s_t y [2], z [2]; leaf l0(a, y, c0); leaf #(.K(-3), .C(pk::B2)) l1(.a(y[1]), .y(z), .c(c1));
always_ff @(posedge clk) q <= y[0] * z[1] + (z[0] <<< 1) - signed'({1'b0, y[1]});
endmodule
