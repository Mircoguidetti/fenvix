module t(input logic clk, input logic [5:0] e, input logic [1:0] a, input logic [2:0] b, input logic [6:0] c, input logic [2:0][5:0][6:0] d, output logic [2:0][41:0] o);
  logic [5:0][6:0] x [3], y [3]; int t; for (genvar g = 0; g < 3; g++) assign y[g] = d[g];
  always_comb begin t = 0; for (int k = 0; k < 3; k++) x[k] = 0; for (int i = 0; i < 3; i++) begin for (int j = 0; j < 6; j++) begin if (int'(j) >= 0 && int'(j) < 3 && int'((j + b) % 6) >= 0 && int'((j + b) % 6) < 6) x[j][(j + b) % 6][6:3] = c + i; t = a + j; end  end end
  for (genvar g = 0; g < 3; g++) assign o[g] = x[g];
endmodule
