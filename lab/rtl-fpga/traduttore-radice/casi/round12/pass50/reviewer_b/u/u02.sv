module u02(input logic clk, input logic [8:0] a, output logic [7:0] y);
  int i; logic [7:0] u; always_comb begin u = '0; for (i = 0; i < 9; i++) u[i] = a[i]; end
  always_ff @(posedge clk) y <= u;
endmodule
