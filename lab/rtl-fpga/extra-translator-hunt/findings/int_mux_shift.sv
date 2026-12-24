// Silent error 6. The value to shift is chosen by a condition, and only one of the two
// choices is a difference of small memory elements: all in one expression, no wire.
module int_mux_shift(input logic clk, input logic i, c, input logic [7:0] a, output logic [31:0] q);
  logic [7:0] m [0:1];
  always_ff @(posedge clk) m[i] <= a;
  assign q = (c ? m[0] - m[1] : 32'd0) >> 4;
endmodule
