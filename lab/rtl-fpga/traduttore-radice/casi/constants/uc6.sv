module uc6(input clk, input a, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
typedef logic [(('1 + 0) > 5 ? 5 : 2):0] t_t; t_t w; assign w = d; always @(posedge clk) q <= ~w + $bits(t_t);
endmodule
