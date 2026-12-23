module concat_lhs_signed(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg signed [3:0] x; reg [3:0] y; always @(posedge clk) begin {x, y} = e; q <= x + y; end
endmodule

