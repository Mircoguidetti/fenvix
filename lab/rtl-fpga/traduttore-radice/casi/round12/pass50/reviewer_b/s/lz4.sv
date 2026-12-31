module lz4 #(parameter N=SIZE, H=32)(input logic clk, input logic v, input logic [N-1:0][7:0] d, output logic [$clog2(H)-1:0] off, output logic [$clog2(N):0] len);
  logic [H-1:0][7:0] h; logic [H+N-1:0][7:0] w; assign w = {d, h}; logic [$clog2(N):0] l [H];
  always_comb for (int o = 0; o < H; o++) begin l[o] = 0; for (int i = 0; i < N; i++) if (w[o+i] == d[i]) l[o] = l[o] + 1; else break; end
  always_ff @(posedge clk) if (v) begin h <= w[H+N-1 -: H]; off <= '0; len <= '0; for (int o = 0; o < H; o++) begin automatic logic b = 1; for (int k = 0; k < H; k++) if (l[k] > l[o] || (l[k] == l[o] && k < o)) b = 0; if (b) begin off <= o; len <= l[o]; end end end
endmodule
