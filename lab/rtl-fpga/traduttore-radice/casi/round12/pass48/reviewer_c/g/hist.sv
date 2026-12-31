// accumulate with forwarding: banks of counters read, add, write back, several stages of bypass
module t #(parameter N = 64, A = 8, W = 24) (input logic clk, rst_n, input logic [N-1:0] v, input logic [N-1:0][A-1:0] a, input logic signed [N-1:0][15:0] d, input logic [A-1:0] ra, input logic [$clog2(N)-1:0] rb, output logic signed [W-1:0] q);
  logic signed [W-1:0] rd [N], s2 [N], s3 [N]; logic [N-1:0] v1, v2, v3; logic [N-1:0][A-1:0] a1, a2, a3; logic signed [N-1:0][15:0] d1; logic signed [W-1:0] col [N];
  for (genvar i = 0; i < N; i++) begin : b logic signed [W-1:0] m [2**A]; logic signed [W-1:0] op; logic signed [W:0] sum;
    always_ff @(posedge clk) begin if (v2[i]) m[a2[i]] <= s2[i]; rd[i] <= m[a[i]]; col[i] <= m[ra]; end
    assign op = v2[i] && a2[i] == a1[i] ? s2[i] : v3[i] && a3[i] == a1[i] ? s3[i] : rd[i]; assign sum = op + d1[i];
    always_ff @(posedge clk) begin s2[i] <= sum[W] != sum[W-1] ? {sum[W], {(W-1){~sum[W]}}} : sum[W-1:0]; s3[i] <= s2[i]; a1[i] <= a[i]; a2[i] <= a1[i]; a3[i] <= a2[i]; d1[i] <= d[i]; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {v1, v2, v3} <= '0; else {v1, v2, v3} <= {v, v1, v2};
  assign q = col[rb];
endmodule
