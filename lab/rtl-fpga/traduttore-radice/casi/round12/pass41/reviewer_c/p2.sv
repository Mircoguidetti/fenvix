module p2 #(parameter N = 13) (input logic clk, rst_n, input logic [N-1:0] r, output logic [N-1:0] g, output logic [N-1:0] h);
  localparam int W = 1 << $clog2(N); logic [2*W-1:1] t; logic [W-1:0] p;
  for (genvar i = 0; i < W; i++) if (i < N) assign p[i] = r[i]; else assign p[i] = 1'b0;
  for (genvar i = 1; i < 2*W; i++) if (i >= W) assign t[i] = p[i-W]; else assign t[i] = t[2*i] | t[2*i+1];
  logic [2*W-1:1] a; assign a[1] = t[1]; for (genvar i = 1; i < W; i++) begin assign a[2*i] = a[i] & t[2*i]; assign a[2*i+1] = a[i] & ~t[2*i]; end
  assign g = a[W +: N]; always_ff @(posedge clk or negedge rst_n) for (int i = 0; i < N; i++) if (!rst_n) h[i] <= 0; else if (g[i]) h[i] <= ~h[i];
endmodule
