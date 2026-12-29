module g5 #(parameter W=8)(input logic clk, input logic [W-1:0] a [4][4], input logic [W-1:0] b [4][4], input logic [1:0] i,j, output logic [2*W+1:0] c, output logic [W-1:0] tr [4]);
 logic [2*W+1:0] p [4][4]; always_ff @(posedge clk) foreach (p[r,s]) begin automatic logic [2*W+1:0] t='0; for (int k=0;k<4;k++) t+=a[r][k]*b[k][s]; p[r][s]<=t; end assign c=p[i][j]; for (genvar k=0;k<4;k++) assign tr[k]=a[k][j];
endmodule
