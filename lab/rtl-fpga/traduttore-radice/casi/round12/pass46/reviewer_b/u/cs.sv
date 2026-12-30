module cs #(N=32, K=8, W=8) (input clk, input [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q);
 logic [W-1:0] o [N]; always_comb begin logic [$clog2(N+1)-1:0] cnt [K]; logic [$clog2(N+1)-1:0] pos [K]; for (int i=0;i<K;i++) cnt[i] = 0; for (int i=0;i<N;i++) cnt[d[i][2:0]]++; pos[0] = 0; for (int i=1;i<K;i++) pos[i] = pos[i-1] + cnt[i-1]; for (int i=0;i<N;i++) o[i] = 0; for (int i=0;i<N;i++) begin o[pos[d[i][2:0]][$clog2(N)-1:0]] = d[i]; pos[d[i][2:0]]++; end end
 always_ff @(posedge clk) foreach (o[i]) q[i] <= o[i];
endmodule
