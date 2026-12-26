// the instance `x/y` (an escaped name) and the instance y of x: the converter calls both registers `x/y/t`
module leaf(input clk, input [7:0] d, output reg [7:0] r); reg [7:0] t; always @(posedge clk) begin t <= t + d; r <= t; end endmodule
module mid(input clk, input [7:0] d, output [7:0] r); leaf y(clk, d, r); endmodule
module twice(input clk, input [7:0] d, output reg [7:0] q); wire [7:0] a, b;
  leaf \x/y (clk, d, a); mid x(clk, d ^ 8'h31, b); always @(posedge clk) q <= a ^ b;
endmodule
