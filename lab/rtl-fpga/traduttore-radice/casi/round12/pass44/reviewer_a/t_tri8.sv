module tri_(input clk, en, input [2:0] k, input [7:0][7:0][15:0] a, input ld, output logic [7:0][7:0][15:0] m);
 always_ff @(posedge clk) if (ld) m<=a; else if (en) for (int i=0;i<8;i++) for (int j=0;j<8;j++) if (i>k && j>=k) m[i][j] <= m[i][j] - 16'(m[i][k]*m[k][j]); endmodule
