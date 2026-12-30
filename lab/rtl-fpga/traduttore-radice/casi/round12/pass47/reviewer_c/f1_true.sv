// the place does come from the array, through a local variable that ends at 0: the note must stay
module f1_true (input logic clk, input logic [79:0] d, input logic [2:0] h, input logic [7:0][79:0] a, output logic [79:0] q);
  logic [79:0] m [8]; logic [2:0] k;
  always_comb begin for (int i = 0; i < 8; i++) m[i] = a[i]; k = h; for (int i = 0; i < 3; i++) begin m[k][79:8] = 72'(d >> i); k = m[k][2:0]; m[k] = d; end k = 0; q = m[h]; end
endmodule
