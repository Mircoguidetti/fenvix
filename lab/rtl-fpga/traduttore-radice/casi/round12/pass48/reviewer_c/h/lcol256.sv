module t #(parameter N = 256, W = 8) (input logic clk, input logic [N-1:0] keep, input logic [N-1:0][W-1:0] d, input logic v, last, output logic ov, output logic [N-1:0][W-1:0] o, output logic [N-1:0] ok);
  // byte packer with remainder: 2N shift buffer
  logic [2*N-1:0][W-1:0] b, n; logic [$clog2(N):0] c, cn; logic f;
  always_comb begin n = b; cn = c; f = 1'b0; if (v) for (int i = 0; i < N; i++) if (keep[i]) begin n[cn] = d[i]; cn = cn + 1'b1; end end
  logic [$clog2(N):0] c2; assign c2 = cn;
  always_ff @(posedge clk) begin ov <= 1'b0; b <= n; c <= c2; if (c2 >= N || last) begin ov <= 1'b1; o <= n[N-1:0]; for (int i = 0; i < N; i++) ok[i] <= i < c2; b <= {{(N*W){1'b0}}, n[2*N-1:N]}; c <= last ? '0 : c2 - ($clog2(N)+1)'(N); end end
endmodule
