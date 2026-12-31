module t(input clk, input signed [7:0] a [2][3], input signed [7:0] b [3][2], output logic signed [17:0] c [2][2]);
 always_ff @(posedge clk) for (int i=0;i<2;i++) for (int j=0;j<2;j++) begin automatic logic signed [17:0] s=0; for (int k=0;k<3;k++) s += a[i][k]*b[k][j]; c[i][j] <= s; end
endmodule
