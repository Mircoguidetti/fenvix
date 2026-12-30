module p09(input clk, input [3:0][3:0][7:0] a, input tr, output logic [3:0][3:0][7:0] y, output logic [31:0] c); // slices of 3 dimensions
always_ff @(posedge clk) begin for (int i = 0; i < 4; i++) for (int j = 0; j < 4; j++) y[i][j] <= tr ? a[j][i] : a[i][j]; c <= a[3:0][2]; end endmodule
