// 32 lane permutation: Benes style network with routing bits, generate with arrays of instances and unpacked ports, plus omega
module sw #(parameter int W = 8) (input logic [W-1:0] a, b, input logic x, output logic [W-1:0] y, z); assign {y, z} = x ? {b, a} : {a, b}; endmodule
module g06 #(parameter int N = 32, W = 16, S = 2*$clog2(N)-1) (input logic clk, input logic [N-1:0][W-1:0] d, input logic [S-1:0][N/2-1:0] c, output logic [N-1:0][W-1:0] q);
  logic [W-1:0] t [S+1][N];
  for (genvar i = 0; i < N; i++) begin assign t[0][i] = d[i]; always_ff @(posedge clk) q[i] <= t[S][i]; end
  for (genvar s = 0; s < S; s++) begin : g_s localparam int D = s < $clog2(N) ? N >> (s+1) : N >> (S - s); for (genvar i = 0; i < N; i++) if ((i & D) == 0) begin : g_i localparam int K = (i / (2*D)) * D + i % D;
     if (s == 4) begin logic [W-1:0] r0, r1; sw #(W) u (.a(t[s][i]), .b(t[s][i+D]), .x(c[s][K]), .y(r0), .z(r1)); always_ff @(posedge clk) {t[s+1][i], t[s+1][i+D]} <= {r0, r1}; end
     else sw #(W) u (.a(t[s][i]), .b(t[s][i+D]), .x(c[s][K]), .y(t[s+1][i]), .z(t[s+1][i+D])); end end
endmodule
