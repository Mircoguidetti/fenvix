module d19_bits_size(input clk, input [2:9] a, output reg [15:0] q); reg [3:0] m [1:6]; typedef struct packed { logic [2:0] x; logic y; } s; always @(posedge clk) q <= a + $size(a) + $left(a) * $right(a) + $low(m) + $high(m) + $bits(m) + $bits(s) + $increment(a) + $size(m, 2) + $dimensions(m);
endmodule
