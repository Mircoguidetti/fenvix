module int_reg_shr(input clk, input we, input [1:0] a, input [7:0] d, output logic [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) begin if (we) m[a] <= d; q <= (32'(m[0]) - 32'(m[1])) >> 2; end
endmodule
