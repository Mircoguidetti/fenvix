//T t
// popcount and leading one of N bits with loops, and thermometer
module t(input clk, input [8-1:0] v, output logic [$clog2(8):0] c, l, output logic [8-1:0] th);
 localparam N = 8; logic [$clog2(N):0] x, z; always_comb begin x = 0; for (int i = 0; i < N; i++) x = x + v[i]; z = N; for (int i = N - 1; i >= 0; i--) if (v[i]) begin z = N - 1 - i; break; end end
 always_ff @(posedge clk) begin c <= x; l <= z; for (int i = 0; i < N; i++) th[i] <= i < x; end endmodule
