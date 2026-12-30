module skew(input clk, en, input [15:0][15:0] d, output logic [15:0][15:0] q);
 logic [15:0][15:0][15:0] s; always_ff @(posedge clk) if (en) for (int i=0;i<16;i++) for (int j=0;j<=i;j++) s[i][j] <= j==0 ? d[i] : s[i][j-1]; always_comb for (int i=0;i<16;i++) q[i]=s[i][i]; endmodule
