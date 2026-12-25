module e_add_after(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = ((32'(m[0]) - 32'(m[1])) >> 2) + 32'(m[2]);
endmodule
