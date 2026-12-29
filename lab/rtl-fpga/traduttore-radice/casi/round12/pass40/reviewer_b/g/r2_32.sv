// 40 x 40 grid of 48 bit accumulators, in one module, border wired, read by row
module r2_32 #(parameter N=32)(input clk, rst_n, input [N-1:0] en, input signed [N-1:0][7:0] a, input [5:0] row, output logic [N-1:0][47:0] q);
 logic [47:0] g [N][N+1]; for (genvar r=0;r<N;r++) begin assign g[r][0]={{40{a[r][7]}},a[r]}; for (genvar c=0;c<N;c++) always_ff @(posedge clk or negedge rst_n) if (!rst_n) g[r][c+1]<='0; else if (en[c]) g[r][c+1]<=g[r][c]+48'(c); end
 always_comb for (int c=0;c<N;c++) q[c]= row<N ? g[row][c+1] : '0;
endmodule
