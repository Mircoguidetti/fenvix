module h01(input logic clk, input logic [1:0] r, input logic [2:0] j, input logic [3:0] k, input logic d, output logic [2:0][7:0][9:0] t);
  always_ff @(posedge clk) if (k < 10) t[r][j][k] <= d;
endmodule
