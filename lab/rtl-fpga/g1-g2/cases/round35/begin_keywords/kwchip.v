`begin_keywords "1364-2005"
module core_top(input wire clk, output reg [7:0] q);
  reg logic;
  initial q = 0;
  always @(posedge clk) q <= q + 1;
endmodule
`end_keywords
