module int_auto_shr(input clk, input we, input [1:0] a, input [7:0] d, output logic [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  always_comb begin automatic logic [31:0] t = 32'(m[0]) - 32'(m[1]); q = t >> 3; end
endmodule
