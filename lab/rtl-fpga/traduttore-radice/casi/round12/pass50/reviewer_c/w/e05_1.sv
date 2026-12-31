`define SZ 1
// matrix transposer by shift both ways, triangular skew with generate of different lengths, unpacked arrays of different size inside generate, streaming operators and foreach on packed
module dly #(parameter int W = 8, N = 0) (input logic clk, en, input logic [W-1:0] d, output logic [W-1:0] q); if (N == 0) assign q = d; else begin : g logic [W-1:0] s [N]; always_ff @(posedge clk) if (en) begin s[0] <= d; for (int i = 1; i < N; i++) s[i] <= s[i-1]; end assign q = s[N-1]; end endmodule
module e05 #(parameter int N = `ifdef SZ `SZ `else 8 `endif) (input logic clk, rst_n, en, input logic [N-1:0][7:0] d, output logic [N-1:0][7:0] q, sk, output logic [N*8-1:0] rv);
  logic dir; logic [$clog2(N)-1:0] c; logic [N-1:0][N-1:0][7:0] m; logic [N-1:0][7:0] sn;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c <= '0; dir <= 0; end else if (en) begin c <= c + 1; if (&c) dir <= ~dir; end
  always_ff @(posedge clk) if (en) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) if (dir) m[i][j] <= j == N - 1 ? d[i] : m[i][j+1]; else m[i][j] <= i == N - 1 ? d[j] : m[i+1][j];
  always_comb for (int i = 0; i < N; i++) q[i] = dir ? m[i][0] : m[0][i];
  for (genvar i = 0; i < N; i++) begin : sk1 dly #(8, i) a (.clk, .en, .d(q[i]), .q(sn[i])); dly #(8, N - 1 - i) b (.clk, .en, .d(sn[i]), .q(sk[i])); end
  assign rv = {<<8{{<<4{m[3]}}}};
endmodule
