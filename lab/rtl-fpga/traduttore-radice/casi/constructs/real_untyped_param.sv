module real_untyped_param(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  parameter F = 50.0; parameter N = F / 3.0; reg [7:0] t; always @(posedge clk) begin t = N; q <= t + d; end
endmodule

