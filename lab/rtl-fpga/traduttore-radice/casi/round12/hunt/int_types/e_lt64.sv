module e_lt64(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = 64'(32'(m[0]) - 32'(m[1])) < 64'(k);
endmodule
