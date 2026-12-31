module t #(parameter N=256,L=32,W=16)(input clk, rst, input [L-1:0] v, input [L-1:0][$clog2(N)-1:0] k, input [$clog2(N)-1:0] a, output logic [W-1:0] q);
 logic [N-1:0][W-1:0] h, n;
 always_comb begin n=h; for (int i=0;i<L;i++) if (v[i]) n[k[i]] = n[k[i]] + 1'b1; end
 always_ff @(posedge clk) if (rst) h<='0; else h<=n; assign q = h[a];
endmodule
