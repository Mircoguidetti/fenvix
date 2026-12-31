// matrix by vector 64x64 int8, all in one tick, sums in levels
module t #(N=64, LN=6)(input logic clk, input logic we, input logic [5:0] wr, input logic signed [N-1:0][7:0] w, x, output logic signed [N-1:0][21:0] y);
 logic signed [7:0] m [N][N]; logic signed [15:0] p [N][N]; 
 always_ff @(posedge clk) if (we) for (int j = 0; j < N; j++) m[wr][j] <= w[j];
 always_ff @(posedge clk) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) p[i][j] <= m[i][j] * $signed(x[j]);
 for (genvar i = 0; i < N; i++) begin logic signed [21:0] s [LN+1][N]; always_comb begin for (int l = 0; l <= LN; l++) for (int j = 0; j < N; j++) s[l][j] = 0; for (int j = 0; j < N; j++) s[0][j] = p[i][j]; for (int l = 0; l < LN; l++) for (int j = 0; j < (N >> (l+1)); j++) s[l+1][j] = s[l][2*j] + s[l][2*j+1]; end always_ff @(posedge clk) y[i] <= s[LN][0]; end
endmodule
