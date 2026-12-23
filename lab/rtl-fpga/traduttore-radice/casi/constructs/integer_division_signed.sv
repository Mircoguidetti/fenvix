module integer_division_signed(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  integer x; always @(posedge clk) begin x = e; q <= x / 3 + x % 5; end
endmodule

