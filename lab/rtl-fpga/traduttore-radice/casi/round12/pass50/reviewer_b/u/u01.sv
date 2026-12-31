module u01(input logic clk, input logic [8:0] a, output logic [7:0] y);
  logic [7:0] u; always_comb begin u = '0; for (int i = 0; i < 9; i++) u[i] = a[i]; end
  always_ff @(posedge clk) y <= u;
endmodule
