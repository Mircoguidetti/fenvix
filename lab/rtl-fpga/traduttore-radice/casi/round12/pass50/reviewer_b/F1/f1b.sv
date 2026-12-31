// weights: 5 rows, 4 columns of 12 bits, sign written by itself
module f1b(input logic clk, input logic we, input logic [2:0] r, input logic [1:0] c, input logic s, output logic [4:0][3:0][11:0] w);
  always_ff @(posedge clk) if (we) w[r][c][11] <= s;
endmodule
