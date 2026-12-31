module r04(input logic clk, input logic [1:0] r, input logic [2:0] j, input logic [1:0] d, output logic [2:0][4:0][3:0] t);
  always_ff @(posedge clk) if (j < 5) t[r][j][2:1] <= d;
endmodule
