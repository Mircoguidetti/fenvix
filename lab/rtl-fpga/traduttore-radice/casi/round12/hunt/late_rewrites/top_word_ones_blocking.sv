module top_word_ones_blocking(input clk, input [6:0] s, output logic [69:0] q, output logic z, output logic [31:0] t);
  logic [69:0] r;
  always_comb begin r = 0; r[s +: 9] = 9'h1ff; q = r; z = ^r; t = 32'(r >> 60); end
endmodule
