`begin_keywords "1364-2001"
module q(input clk, input we, input [3:0] a, output reg [3:0] o);
  reg [3:0] logic; reg [3:0] bit;
  always @(posedge clk) begin if (we) logic <= 4'd6; bit <= a; o <= logic ^ bit; end
endmodule
`end_keywords
