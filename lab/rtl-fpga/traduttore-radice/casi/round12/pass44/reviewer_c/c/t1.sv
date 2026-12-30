module t1a #(parameter int N = 32, W = 8) (input logic clk, input logic [N-1:0][W-1:0] d, output logic [W+$clog2(N)-1:0] q); // adder tree in array of packed
  localparam int S = $clog2(N); logic [N-1:0][W+S-1:0] t [S+1];
  always_comb begin for (int s = 0; s <= S; s++) t[s] = '0; for (int i = 0; i < N; i++) t[0][i] = (W+S)'(d[i]);
    for (int s = 0; s < S; s++) for (int i = 0; i < (N >> (s+1)); i++) t[s+1][i] = t[s][2*i] + t[s][2*i+1]; end
  always_ff @(posedge clk) q <= t[S][0]; endmodule
module t1b #(parameter int N = 32, W = 8) (input logic clk, input logic [N-1:0][W-1:0] d, input logic [$clog2(N)-1:0] r, output logic [N-1:0][W-1:0] q); // rotator
  localparam int S = $clog2(N); logic [N-1:0][W-1:0] t [S+1];
  always_comb begin t[0] = d; for (int s = 0; s < S; s++) begin t[s+1] = t[s]; for (int i = 0; i < N; i++) if (r[s]) t[s+1][i] = t[s][(i + (1 << s)) % N]; end end
  always_ff @(posedge clk) q <= t[S]; endmodule
module t1c #(parameter int N = 32, W = 8) (input logic clk, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q); // odd-even merge sort, array of stages
  localparam int S = $clog2(N); logic [N-1:0][W-1:0] t [S+1];
  always_comb begin t[0] = d; for (int s = 0; s < S; s++) begin t[s+1] = t[s]; for (int i = 0; i < N; i++) if (((i >> s) & 1) == 0) begin if (t[s][i] > t[s][i + (1 << s)]) begin t[s+1][i] = t[s][i + (1 << s)]; t[s+1][i + (1 << s)] = t[s][i]; end end end end
  always_ff @(posedge clk) q <= t[S]; endmodule
module t1d #(parameter int N = 32, W = 8) (input logic clk, input logic [N-1:0] g, p, output logic [N-1:0] q); // Kogge-Stone in array
  localparam int S = $clog2(N); logic [N-1:0] G [S+1], P [S+1];
  always_comb begin G[0] = g; P[0] = p; for (int s = 0; s < S; s++) begin for (int i = 0; i < N; i++) if (i >= (1 << s)) begin G[s+1][i] = G[s][i] | (P[s][i] & G[s][i-(1<<s)]); P[s+1][i] = P[s][i] & P[s][i-(1<<s)]; end else begin G[s+1][i] = G[s][i]; P[s+1][i] = P[s][i]; end end end
  always_ff @(posedge clk) q <= G[S]; endmodule
module t1e #(parameter int N = 32, W = 8) (input logic clk, input logic [N-1:0][W-1:0] d, input logic [N-1:0] v, output logic [N-1:0][W-1:0] q); // omega/butterfly gather: each stage OR two lanes
  localparam int S = $clog2(N); logic [N-1:0][W-1:0] t [S+1]; logic [N-1:0] u [S+1];
  always_comb begin for (int s = 0; s <= S; s++) begin t[s] = '0; u[s] = '0; end t[0] = d; u[0] = v; for (int s = 0; s < S; s++) for (int i = 0; i < N; i++) if (u[s][i]) begin t[s+1][i ^ (d[i][s%W] ? (1 << s) : 0)] |= t[s][i]; u[s+1][i] = 1'b1; end end
  always_ff @(posedge clk) q <= t[S]; endmodule
