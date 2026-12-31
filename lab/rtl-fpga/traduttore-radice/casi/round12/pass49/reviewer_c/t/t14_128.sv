//C t14 clk=2
// run length decoder: up to 4 (value, run) pairs a cycle fill N lanes, sequential position; delta decoder prefix
module t14 #(parameter N = 128, P = 8)(input clk, input [P-1:0][7:0] v, input [P-1:0][$clog2(N):0] r, output logic [N-1:0][7:0] o, output logic [$clog2(N):0] n, output logic [N-1:0][15:0] cs, output logic [P-1:0] used);
  logic [$clog2(N):0] p; logic [N-1:0][7:0] t; logic [N-1:0][15:0] a;
  always_comb begin p = '0; t = '0; used = '0; for (int i = 0; i < P; i++) if (p + r[i] <= N) begin for (int k = 0; k < N; k++) if (k >= p && k < p + r[i]) t[k] = v[i]; p = p + r[i]; used[i] = 1; end else break; a[0] = 16'(t[0]); for (int k = 1; k < N; k++) a[k] = a[k-1] + 16'(signed'(t[k])); end
  always_ff @(posedge clk) begin o <= t; n <= p; cs <= a; end
endmodule
