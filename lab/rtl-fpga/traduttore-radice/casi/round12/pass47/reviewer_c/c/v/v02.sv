// pooling + upsample line unit with parameterised generate if, multi-rate counters, functions with default args, nested ternaries, wildcard ports, mixed = and <= locals, foreach with 3 dims, macros
`define MAX(a, b) (((a) > (b)) ? (a) : (b))
module v02 #(parameter int CH = 8, W = 16, K = 3) (input logic clk, rst_n, input logic v, input logic [1:0] mode, input logic signed [CH-1:0][7:0] x, output logic ov, output logic signed [CH-1:0][7:0] y, output logic [3:0][CH-1:0][1:0] hist);
  typedef enum logic [1:0] {P_MAX, P_AVG, P_MIN, P_L1} pm_e; logic signed [7:0] win [K][K][CH], lb [K-1][W][CH]; logic [$clog2(W)-1:0] c; logic [1:0] r, sc, sr; logic go; pm_e m;
  function automatic logic signed [7:0] red(input logic signed [7:0] a [K][K][CH], input int ch, input pm_e m = P_MAX); automatic logic signed [12:0] s = m == P_MAX ? -13'sd128 : m == P_MIN ? 13'sd127 : '0; for (int i = 0; i < K; i++) for (int j = 0; j < K; j++) case (m) P_MAX: s = `MAX(s, 13'(a[i][j][ch])); P_MIN: s = a[i][j][ch] < s ? 13'(a[i][j][ch]) : s; P_AVG: s += 13'(a[i][j][ch]); P_L1: s += a[i][j][ch][7] ? -13'(a[i][j][ch]) : 13'(a[i][j][ch]); endcase
    if (m == P_AVG || m == P_L1) begin s = 13'((26'(s) * 26'sd455) >>> 12); if (s > 127) s = 127; end return 8'(s); endfunction
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c <= '0; r <= '0; go <= 0; m <= P_MAX; ov <= 0; hist <= '0; end else begin go <= 0; ov <= go; m <= pm_e'(mode);
    if (v) begin for (int k = 0; k < CH; k++) begin for (int i = 0; i < K; i++) for (int j = 0; j < K-1; j++) win[i][j][k] <= win[i][j+1][k]; win[K-1][K-1][k] <= x[k]; for (int i = 0; i < K-1; i++) begin win[i][K-1][k] <= lb[i][c][k]; lb[i][c][k] <= i == K-2 ? x[k] : lb[i+1][c][k]; end end
      if (c == W-1) begin c <= 0; r <= r == K-1 ? 0 : r + 1; end else c <= c + 1; go <= r == K-1 && (c % K) == K-1; end
    if (go) foreach (y[k]) begin y[k] <= red(win, k, m); hist[mode][k] <= hist[mode][k] + 1'b1; end end
endmodule
