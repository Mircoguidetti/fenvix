module sortn #(N=32, W=16) (input clk, input [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, output logic [W-1:0] med);
 logic [W-1:0] t [N]; always_comb begin for (int i=0;i<N;i++) t[i] = d[i]; for (int i=0;i<N;i++) for (int j=0;j<N-1-i;j++) if (t[j] > t[j+1]) begin automatic logic [W-1:0] x = t[j]; t[j] = t[j+1]; t[j+1] = x; end end
 always_ff @(posedge clk) begin for (int i=0;i<N;i++) q[i] <= t[i]; med <= t[N/2]; end
endmodule
