module stream_left_even_wide(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  reg [3:0] t; reg [3:0] u; always @(posedge clk) begin {<<2{t, u}} = {d, c}; q <= {t, u}; end
endmodule
