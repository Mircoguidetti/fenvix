module sext_bit_local(input clk, input [7:0] a, b, output logic signed [31:0] q, output logic signed [7:0] r, output logic [63:0] t);
  always_comb begin automatic logic signed s = a < b; q = s; r = s >>> 1; t = 64'(s); end
endmodule
