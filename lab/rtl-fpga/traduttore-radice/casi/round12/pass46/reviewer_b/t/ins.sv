module ins #(N=64, W=16) (input clk, rst, push, pop, input [W-1:0] d, output logic [W-1:0] top, output logic [6:0] n);
 logic [W-1:0] t [N]; always_ff @(posedge clk) if (rst) n <= 0; else begin automatic int p = 0; if (push && n < N) begin for (int i=0;i<N;i++) if (i < n && t[i] <= d) p = i + 1; for (int i=N-1;i>0;i--) if (i > p) t[i] <= t[i-1]; t[p] <= d; n <= n + 1; end else if (pop && n != 0) begin for (int i=0;i<N-1;i++) t[i] <= t[i+1]; n <= n - 1; end end assign top = t[0];
endmodule
