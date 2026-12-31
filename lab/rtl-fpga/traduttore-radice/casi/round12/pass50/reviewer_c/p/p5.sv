module p5 (input logic clk, input logic [2:0] r, input logic [2:0] i, input logic d, input logic [2:0][4:0] v, output logic y);
  always_ff @(posedge clk) y <= v[r][i];
endmodule
