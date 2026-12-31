module r12(input logic clk, input logic [1:0] r, input logic [2:0] j, input logic [2:0] k, input logic d, output logic [2:0][4:0][6:0] t);
  always_ff @(posedge clk) if (r < 3 && j < 5 && k < 7) t[r][j][k] <= d;
endmodule
