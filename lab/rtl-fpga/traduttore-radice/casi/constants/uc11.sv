module uc11(input clk, input a, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
integer i; always @(posedge clk) begin q = 0; repeat (2'd3 + 2'd2) q = q + d; end
endmodule
