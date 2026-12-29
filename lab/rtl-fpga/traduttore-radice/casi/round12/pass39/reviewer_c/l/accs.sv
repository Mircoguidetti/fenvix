module accs #(parameter N=45)(input clk, clr, input [N-1:0][7:0] a, b, input [5:0] r, c, output logic [31:0] q);
 logic [31:0] s [N][N];
 always_ff @(posedge clk) for (int i=0;i<N;i++) for (int j=0;j<N;j++) s[i][j] <= (clr ? 32'd0 : s[i][j]) + a[i]*b[j];
 assign q = s[r%N][c%N];
endmodule
