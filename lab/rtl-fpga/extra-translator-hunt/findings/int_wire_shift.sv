// Silent error 5. An unsigned 32-bit wire holds the difference of two small
// memory elements and is then shifted right. The standard shifts zeros in.
module int_wire_shift(input logic clk, input logic i, input logic [7:0] a, output logic [31:0] q);
  logic [7:0] m [0:1];
  always_ff @(posedge clk) m[i] <= a;
  wire [31:0] d = m[0] - m[1];
  assign q = d >> 4;
endmodule
