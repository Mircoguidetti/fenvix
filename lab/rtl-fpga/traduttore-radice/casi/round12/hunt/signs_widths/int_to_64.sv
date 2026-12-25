module int_to_64(input clk, input we, input [1:0] a, input [15:0] d, output [63:0] q, output [63:0] c, output [32:0] e, output [99:0] w);
  logic [15:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = 64'({16'b0, m[0]} - {16'b0, m[1]});
  assign c = {32'(m[0]) - 32'(m[1]), 32'(m[2]) - 32'(m[3])};
  assign e = {1'b0, 32'(m[0]) - 32'(m[1])} + 33'd1;
  assign w = 100'(32'(m[0]) - 32'(m[1]));
endmodule
