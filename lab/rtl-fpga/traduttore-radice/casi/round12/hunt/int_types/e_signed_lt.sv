module e_signed_lt(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'($signed(m[0]) < $signed(m[1])) - 32'($signed(m[2]) < 0)) >> 1;
endmodule
