// a clock behind an adder of 32 bits: the time to translate must not grow with its depth
module deep_clock_32(input clk, input [31:0] a, input [31:0] b, input [7:0] d, output reg [7:0] q, output reg [7:0] r);
  reg en; wire [31:0] s = a + b * 3 + {a[0], b[31:1]}; always_latch if (!clk) en = ^(s - a) & (s > b); wire g = clk & en;
  always @(posedge g) q <= d; always @(posedge clk) r <= q + d;
endmodule
