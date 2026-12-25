module int_shl_shr(input clk, input we, input [1:0] a, input [15:0] d, output [31:0] q);
  logic [15:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (({16'b0, m[0]} - {16'b0, m[1]}) << 1) >> 4;
endmodule
