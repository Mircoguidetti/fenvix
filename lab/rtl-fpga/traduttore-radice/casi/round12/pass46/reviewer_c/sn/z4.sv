module z4(input clk, input [3:0][1:0][7:0] a, input [1:0] i, input j, output logic [1:0][7:0] y, output logic [7:0] x, output logic [3:0][7:0] t); // slices of a grid by column
always_ff @(posedge clk) begin y <= a[i]; x <= a[i][j]; for (int k = 0; k < 4; k++) t[k] <= a[k][~j]; end endmodule
