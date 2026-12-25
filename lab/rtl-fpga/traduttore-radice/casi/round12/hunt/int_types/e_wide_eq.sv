module e_wide_eq(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'({k,k,k} == {3{24'b0,m[0]}}) - 32'({k,k,k} != {k,k,k})) >> 1;
endmodule
