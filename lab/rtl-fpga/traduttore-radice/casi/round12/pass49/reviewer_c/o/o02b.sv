//C o02 clk=2
// PRBS/BIST, clock-gated accumulators with `iff`, coverage-style counters, $past-free edge detectors, generate if/else chains, arrays of instances, part select -: and unpacked multi-dim
module o02 #(parameter int N = 3, parameter int KIND [N] = '{0, 1, 2})(input clk, rst_n, input en, input [N-1:0] sel, input [31:0] d, output logic [N-1:0][15:0] y, output logic [31:0] l, output logic [N-1:0][3:0] c, output logic e, output logic [1:0][3:0][7:0] w);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) l <= 32'h1; else if (en) l <= {l[30:0], l[31] ^ l[21] ^ l[1] ^ l[0]};
  for (genvar i = 0; i < N; i++) begin : g if (KIND[i] == 0) begin : a always_ff @(posedge clk) if (sel[i]) y[i] <= d[31 -: 16] + l[15:0]; end else if (KIND[i] == 1) begin : b logic [15:0] t; always_comb begin t = d[15:0]; t[7 -: 4] = l[3:0]; end always_ff @(posedge clk) if (sel[i]) y[i] <= t; end else begin : c_ assign y[i] = sel[i] ? d[i*4 +: 16] : l[31 - i -: 16]; end end
  cnt u[N-1:0](.clk, .rst_n, .en(sel), .c(c)); logic q; always_ff @(posedge clk) q <= en; assign e = en & ~q;
  logic [7:0] m [2][4]; always_ff @(posedge clk) if (en) begin m[d[2]][d[1:0]] <= d[15:8]; m[~d[2]][l[1:0]] <= d[23:16]; end always_comb foreach (m[i, j]) w[i][j] = m[i][j];
endmodule
module cnt(input clk, rst_n, en, output logic [3:0] c); always_ff @(posedge clk or negedge rst_n) if (!rst_n) c <= '0; else c <= c + 4'(en); endmodule
