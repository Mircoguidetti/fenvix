module t #(parameter N=32)(input clk, ld, en, clr, input [4:0] row, col, input [31:0] wd, input [N-1:0][31:0] x, output logic [N-1:0][31:0] o);
 logic [31:0] p [N][N];
 always_ff @(posedge clk) begin
  if (en) for (int i=0;i<N;i++) for (int j=0;j<N;j++) p[i][j] <= i==0 ? x[j] : p[i-1][j];
  if (ld) p[row][col] <= wd; end
 for (genvar j=0;j<N;j++) assign o[j] = p[N-1][j];
endmodule
