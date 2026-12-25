module wht10 #(parameter L=10, N=1<<L)(input clk, input [N-1:0][7:0] x, output logic [N-1:0][15:0] y);
 logic signed [15:0] s [L+1][N];
 always_comb begin
  for (int i=0;i<N;i++) s[0][i] = 16'(signed'(x[i]));
  for (int l=0;l<L;l++) for (int i=0;i<N;i++) s[l+1][i] = i[l] ? s[l][i ^ (1<<l)] - s[l][i] : s[l][i] + s[l][i ^ (1<<l)];
 end
 always_ff @(posedge clk) for (int i=0;i<N;i++) y[i] <= s[L][i];
endmodule
