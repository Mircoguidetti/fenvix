module g03(input logic clk, input logic [1:0] r, input logic [2:0] j, input logic [1:0] k, input logic [2:0] d, output logic [2:0][6:0][2:0][2:0] t);
  always_ff @(posedge clk) if (j < 7 && k < 3) t[r][j][k] <= d;
endmodule
