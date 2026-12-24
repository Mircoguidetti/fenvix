module t(input clk, input [1:0] i, j, input [7:0] a, output [7:0] y);
 logic [7:0] m [2][4][4]; for (genvar g=0; g<2; g++) always_ff @(posedge clk) if (a[g]) m[g][i][j] <= a;
 assign y = m[a[7]][i][j];
endmodule
