module t #(parameter N=8, W=32)(input logic clk, rst, input logic [N-1:0] v, input logic [N-1:0][2:0] dst, input logic [N-1:0][W-1:0] d, input logic [N-1:0] rd, output logic [N-1:0] g, ov, output logic [N-1:0][W-1:0] o);
 logic [N-1:0][N-1:0] rq, gn; logic [2:0] pt [N]; for (genvar j=0;j<N;j++) begin : out always_comb begin gn[j] = '0; for (int i=0;i<N;i++) rq[j][i] = v[i] && dst[i] == j; for (int k=N-1;k>=0;k--) begin automatic int i = (pt[j]+k) % N; if (rq[j][i]) gn[j] = N'(1) << i; end end
 always_ff @(posedge clk) if (rst) begin ov[j] <= 0; pt[j] <= 0; end else if (!ov[j] || rd[j]) begin ov[j] <= |gn[j]; for (int i=0;i<N;i++) if (gn[j][i]) begin o[j] <= d[i]; pt[j] <= 3'(i+1); end end end
 always_comb begin g = 0; for (int j=0;j<N;j++) if (!ov[j] || rd[j]) g |= gn[j]; end endmodule
