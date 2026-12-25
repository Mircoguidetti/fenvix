module int_cond(input clk, input we, s, input [1:0] a, input [15:0] d, output [31:0] h, output [31:0] g);
  logic [15:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign h = (s ? 32'(m[0]) - 32'(m[1]) : ~32'(m[2])) >> 9;
  wire [31:0] x = s ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]);
  assign g = x >> 1;
endmodule
