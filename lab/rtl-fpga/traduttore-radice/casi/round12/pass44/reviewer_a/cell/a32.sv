typedef struct packed {logic [7:0] w; logic [23:0] s;} pe_t;
module t #(parameter N=32)(input clk, ld, en, clr, input [$clog2(N)-1:0] row, col, input [7:0] wd, input [N-1:0][7:0] x, output logic [N-1:0][23:0] o);
 pe_t p [N][N];
 always_ff @(posedge clk) begin
  if (ld) p[row][col].w <= wd;
  if (en) for (int i=0;i<N;i++) for (int j=0;j<N;j++) p[i][j].s <= clr ? '0 : (i==0 ? 24'd0 : p[i-1][j].s) + p[i][j].w * x[i]; end
 for (genvar j=0;j<N;j++) assign o[j] = p[N-1][j].s;
endmodule
