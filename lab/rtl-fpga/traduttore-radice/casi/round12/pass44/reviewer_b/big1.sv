// a scratchpad of 4 banks 32x32x8, weights loaded by bank, plus an accumulator array, valid shift
module big1 #(parameter N=32)(input clk, rst_n, input [1:0] wb, rb, input [4:0] wrow, input we, input [N-1:0] be, input [N-1:0][7:0] wd, input [N-1:0][7:0] act, input start, output logic [N-1:0][23:0] res, output logic [N-1:0] vld);
 logic [3:0][N-1:0][N-1:0][7:0] w;
 logic [N-1:0][N-1:0][7:0] a;
 logic [N-1:0][N-1:0][23:0] s;
 logic [N-1:0][N-1:0] v;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin a <= '0; s <= '0; v <= '0; end else begin
  for (int i=0;i<N;i++) for (int j=0;j<N;j++) begin
    a[i][j] <= j==0 ? act[i] : a[i][j-1];
    v[i][j] <= j==0 ? start : v[i][j-1];
    s[i][j] <= (i==0 ? 24'd0 : s[i-1][j]) + 24'(signed'(a[i][j]) * signed'(w[rb][i][j]));
  end
 end
 always_ff @(posedge clk) if (we) for (int k=0;k<N;k++) if (be[k]) w[wb][wrow][k] <= wd[k];
 assign res = s[N-1]; for (genvar g=0; g<N; g++) assign vld[g] = v[g][N-1];
endmodule
