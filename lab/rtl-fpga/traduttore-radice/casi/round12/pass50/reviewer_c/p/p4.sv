module p4 (input logic clk, input logic [2:0] r, i, input logic d, output logic [2:0][4:0] v);
  always_ff @(posedge clk) v[r][i] <= d;
endmodule
