module integer_signed(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  integer k; always @(posedge clk) begin k <= e; q <= k / 3; end
endmodule

