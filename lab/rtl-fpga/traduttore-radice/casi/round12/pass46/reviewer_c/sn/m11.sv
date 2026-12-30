module m11(input clk, input [7:0] a [2][3], input [1:0] i, input j, output logic [7:0] y, output logic [47:0] f); // unpacked in two dimensions from ports, 3 columns
always_ff @(posedge clk) begin y <= a[j][i]; for (int r = 0; r < 2; r++) for (int c = 0; c < 3; c++) f[(r*3+c)*8 +: 8] <= a[r][c]; end endmodule
