// round 29 (external, HIGH: a macro body that ends with an empty line)
// every line of the macro ends with a backslash, the macro ends with an empty line
`define BS_SUM(a, b) \
  ((a) + (b)) \

`define BS_WIDTH 8
module bs2(input clk, input [`BS_WIDTH-1:0] d, output reg [`BS_WIDTH-1:0] q);
  initial q = 8'h00;
  always @(posedge clk) q <= `BS_SUM(d, 8'd3);
endmodule
