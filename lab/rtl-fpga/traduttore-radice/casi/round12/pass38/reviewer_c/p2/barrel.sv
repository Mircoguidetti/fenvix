module barrel #(parameter N=32, W=8)(input logic clk, input logic [N-1:0][W-1:0] d, input logic [$clog2(N)-1:0] s, input logic l, output logic [N-1:0][W-1:0] q);
  logic [$clog2(N):0][N-1:0][W-1:0] t; assign t[0] = d;
  for (genvar k=0;k<$clog2(N);k++) for (genvar i=0;i<N;i++) assign t[k+1][i] = s[k] ? t[k][(l ? N + i - (1<<k) : i + (1<<k)) % N] : t[k][i];
  always_ff @(posedge clk) q <= t[$clog2(N)];
endmodule
