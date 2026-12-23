module defparam_k(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [7:0] w; defparam_k_c u(.x(c), .y(w)); defparam u.K = 9; always @(posedge clk) q <= w;
endmodule
module defparam_k_c #(parameter K = 1)(input [5:0] x, output [7:0] y); assign y = x + K; endmodule
