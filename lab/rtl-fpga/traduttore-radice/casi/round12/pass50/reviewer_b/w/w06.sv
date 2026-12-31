module w06(input logic clk, input logic [2:0] r, input logic d, output logic [4:0][2:0] t); always_ff @(posedge clk) for (int i = 0; i < 3; i++) t[r][i] <= d ^ i[0]; endmodule
