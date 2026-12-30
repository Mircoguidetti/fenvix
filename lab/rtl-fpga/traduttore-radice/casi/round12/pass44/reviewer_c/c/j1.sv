// quantised matmul "vector-matrix" engine with parameter type ports, generate-if on signedness, output FIFO w/ almost-full, clock-enable tree, ABFT checksum
module mac_cell #(parameter type A = logic signed [7:0], parameter type B = logic signed [3:0], parameter int AC = 20, parameter bit PIPE = 1) (input logic clk, ce, clr, input A a, input B b, output logic signed [AC-1:0] s);
  logic signed [$bits(A)+$bits(B):0] p; if (PIPE) begin : g always_ff @(posedge clk) if (ce) p <= a * b; end else begin : c always_comb p = a * b; end
  logic clr_q; if (PIPE) begin always_ff @(posedge clk) if (ce) clr_q <= clr; end else assign clr_q = clr;
  always_ff @(posedge clk) if (ce) s <= AC'(p) + (clr_q ? AC'(0) : s); endmodule
module j1 #(parameter int R = 4, C = 3) (input logic clk, rst_n, ce, clr, uns, input logic [R-1:0][7:0] a, input logic [R-1:0][C-1:0][3:0] w, output logic signed [C-1:0][19:0] y, output logic signed [23:0] chk, output logic abft, input logic pop, output logic signed [19:0] fo, output logic fe, af, input logic push, input logic [$clog2(C)-1:0] ps);
  logic signed [19:0] s [R][C], u [R][C];
  for (genvar r = 0; r < R; r++) for (genvar c = 0; c < C; c++) begin : cell_ mac_cell m (.clk, .ce, .clr, .a(a[r]), .b(w[r][c]), .s(s[r][c])); mac_cell #(.A(logic [7:0]), .B(logic signed [3:0]), .PIPE(c != 1)) n (.clk, .ce, .clr, .a(a[r]), .b($signed(w[r][c])), .s(u[r][c])); end
  always_comb begin y = '0; for (int c = 0; c < C; c++) for (int r = 0; r < R; r++) y[c] += uns ? u[r][c] : s[r][c]; end
  logic signed [23:0] ref_; always_comb begin chk = '0; ref_ = '0; foreach (s[r, c]) begin chk += 24'(uns ? u[r][c] : s[r][c]); end for (int c = C-1; c >= 0; c--) ref_ = ref_ + 24'($signed(y[c])); abft = chk == ref_; end
  logic signed [19:0] f [5]; logic [2:0] w_, r_; logic [2:0] n; assign fe = n == 0; assign af = n >= 3; assign fo = f[r_];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin {w_, r_, n} <= '0; end else begin case ({push && n < 5, pop && n > 0}) 2'b10: n <= n + 1; 2'b01: n <= n - 1; default: ; endcase if (push && n < 5) begin f[w_] <= ps < C ? $signed(y[ps]) : 20'sd0; w_ <= w_ == 4 ? 0 : w_ + 1; end if (pop && n > 0) r_ <= r_ == 4 ? 0 : r_ + 1; end
endmodule
