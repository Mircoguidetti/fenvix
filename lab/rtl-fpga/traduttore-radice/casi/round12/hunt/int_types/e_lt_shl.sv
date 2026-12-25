module e_lt_shl(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = ((32'(m[0]) << 2) - (32'(m[1]) << 1)) < 32'(m[2]);
endmodule
