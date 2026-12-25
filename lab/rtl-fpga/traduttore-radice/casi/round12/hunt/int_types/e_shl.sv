module e_shl(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (({24'b0,m[0]} << 2) - ({24'b0,m[1]} << 2)) >> 1;
endmodule
