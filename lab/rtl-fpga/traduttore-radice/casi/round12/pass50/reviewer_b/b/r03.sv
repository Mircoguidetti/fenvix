module r03(input logic clk, input logic [1:0] r, input logic [2:0] j, input logic [1:0] b, input logic d, output logic [2:0][4:0][3:0] t);
  always_ff @(posedge clk) if (j < 5) t[r][j][b] <= d;
endmodule
