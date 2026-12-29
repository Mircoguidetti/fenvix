module t1 #(parameter N=64)(input logic clk, input logic ld, input logic [$clog2(N)-1:0] ra, input logic [N-1:0][7:0] w, input logic sh, output logic [N-1:0][7:0] o, input logic [5:0] sel);
 logic [7:0] r [N][N]; always_ff @(posedge clk) if (ld) for (int j=0;j<N;j++) r[ra][j]<=w[j]; else if (sh) for (int i=0;i<N;i++) for (int j=0;j<N;j++) r[i][j]<=r[i][(j+1)%N];
 always_comb for (int i=0;i<N;i++) o[i]=r[i][sel];
endmodule
