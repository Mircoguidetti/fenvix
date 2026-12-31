module n52 (input logic clk, input logic [1:0][1:0][7:0] d, output logic [1:0][1:0][7:0] o);
  logic [1:0][1:0][1:0][7:0] t;
  always_ff @(posedge clk) for (int i = 0; i < 2; i++) for (int j = 0; j < 2; j++) t[i][j] <= j == 0 ? d[i] : t[i][j-1];
  assign o = t[1];
endmodule
