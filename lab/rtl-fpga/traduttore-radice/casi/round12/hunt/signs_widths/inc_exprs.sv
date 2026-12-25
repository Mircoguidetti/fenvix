module inc_exprs(input clk, input [7:0] d, output logic [7:0] a, b, c);
  int i; logic [7:0] x;
  always_ff @(posedge clk) begin x = d; a <= x++; b <= ++x; x += 3; x <<= 1; x ^= d; c <= x--; end
endmodule
