module e_ext_cat_bits(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [44:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = {m[3][4:0], 32'(m[0]) - 32'(m[1]), m[2]};
endmodule
