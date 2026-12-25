module e_ext40_not(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [39:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = {8'h0, ~32'(m[0])};
endmodule
