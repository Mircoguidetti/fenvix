module s6_128 #(parameter N=128)(input clk, input [N-1:0][15:0] d, output logic [N-1:0][15:0] q, output logic [15:0] med);
 logic [15:0] s[N+1][N]; always_comb begin for (int i=0;i<N;i++) s[0][i] = d[i]; for (int l=0;l<N;l++) begin s[l+1] = s[l]; for (int i=l%2;i+1<N;i+=2) if (s[l][i] > s[l][i+1]) begin s[l+1][i] = s[l][i+1]; s[l+1][i+1] = s[l][i]; end end end
 always_ff @(posedge clk) begin for (int i=0;i<N;i++) q[i] <= s[N][i]; med <= s[N][N/2]; end
endmodule
