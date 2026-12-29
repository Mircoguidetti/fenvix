module w7(input logic clk, input logic [7:0] i, input logic [7:0] x [256], output logic [7:0] y, output logic [7:0] z [256]);
  logic [7:0] g [256]; for (genvar k=0;k<256;k++) assign g[k] = x[k] ^ 8'(k >> 1); always_ff @(posedge clk) y <= g[i]; assign z = g; endmodule
