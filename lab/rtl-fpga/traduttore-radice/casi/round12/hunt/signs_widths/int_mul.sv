module int_mul(input clk, input we, input [1:0] a, input [15:0] d, output [31:0] q, output [31:0] h);
  logic [15:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = 32'(m[0]) * 32'(m[1]);
  assign h = (32'(m[0]) * 32'(m[1])) >> 16;
endmodule
