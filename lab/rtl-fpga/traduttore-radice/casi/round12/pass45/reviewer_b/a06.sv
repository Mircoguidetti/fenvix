// crossbar rr arbiter valid/ready
module rr #(N=4)(input clk, rst_n, input [N-1:0] r, input ack, output logic [N-1:0] g);
 logic [N-1:0] mask; wire [N-1:0] mr = r & mask; wire [N-1:0] gm = mr & -mr, gu = r & (~r + 1'b1); assign g = |mr ? gm : gu;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) mask <= '1; else if (ack && |g) mask <= ~((g - 1'b1) | g); endmodule
module a06 #(N=4, W=16)(input clk, rst_n, input [N-1:0] iv, input [N-1:0][1:0] dst, input [N-1:0][W-1:0] d, output logic [N-1:0] ir, output logic [N-1:0] ov, output logic [N-1:0][W-1:0] q, input [N-1:0] ordy);
 logic [N-1:0][N-1:0] rq, gn; logic [N-1:0] can;
 always_comb begin ir = '0; for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) begin rq[j][i] = iv[i] && dst[i] == j; ir[i] |= gn[j][i] & can[j]; end end
 for (genvar j = 0; j < N; j++) begin : o assign can[j] = !ov[j] | ordy[j]; rr #(N) a(clk, rst_n, rq[j], can[j], gn[j]);
  logic [W-1:0] m; always_comb begin m = '0; for (int i = 0; i < N; i++) m |= {W{gn[j][i]}} & d[i]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) ov[j] <= 0; else if (can[j]) ov[j] <= |rq[j];
  always_ff @(posedge clk) if (can[j] && |rq[j]) q[j] <= m; end
endmodule
