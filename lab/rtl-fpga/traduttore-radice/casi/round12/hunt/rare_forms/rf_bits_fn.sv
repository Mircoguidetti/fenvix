module rf_bits_fn(input clk, input [12:0] a, output [31:0] q, r); logic [3:0][2:0] m [0:4]; assign q = $bits(m) + $size(m, 2) + $high(a); assign r = $clog2(a) + $left(m) + $dimensions(m); endmodule
