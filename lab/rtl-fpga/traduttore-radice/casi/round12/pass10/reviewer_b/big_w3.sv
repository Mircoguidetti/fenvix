module w3 #(parameter N=64)(input clk, input [15:0] a [N], output logic [N-1:0] lt [N]); // comparison matrix, rank sort
 always_comb for (int i=0;i<N;i++) begin for (int j=0;j<N;j++) begin lt[i][j] = a[i]<a[j] || (a[i]==a[j] && i<j); end end
 endmodule
