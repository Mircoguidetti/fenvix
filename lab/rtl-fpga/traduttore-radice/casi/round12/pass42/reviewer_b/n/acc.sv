`ifndef N
`define N 32
`endif
// griglia di accumulatori, stato prossimo in always_comb: prima azzera, poi somma
module accn(input logic clk, rst_n, clr, en, ld, input logic [`N-1:0][7:0] a, w, input logic [7:0] r, c, output logic [31:0] y);
 logic [`N-1:0][`N-1:0][31:0] acc_q, acc_d; logic [`N-1:0][`N-1:0][7:0] a_q, a_d, w_q, w_d;
 always_comb begin
  acc_d = acc_q; a_d = a_q; w_d = w_q;
  for (int i = 0; i < `N; i++) for (int j = 0; j < `N; j++) begin
   if (clr) acc_d[i][j] = '0;
   if (ld) w_d[i][j] = i == 0 ? w[j] : w_q[i-1][j];
   if (en) begin a_d[i][j] = j == 0 ? a[i] : a_q[i][j-1]; acc_d[i][j] = acc_d[i][j] + a_q[i][j] * w_q[i][j]; end
  end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc_q <= '0; a_q <= '0; w_q <= '0; end else begin acc_q <= acc_d; a_q <= a_d; w_q <= w_d; end
 assign y = acc_q[r][c];
endmodule
module acco(input logic clk, rst_n, clr, en, ld, input logic [`N-1:0][7:0] a, w, input logic [7:0] r, c, output logic [31:0] y);
 logic [`N-1:0][`N-1:0][31:0] acc_q, acc_d; logic [`N-1:0][`N-1:0][7:0] a_q, a_d, w_q, w_d;
 always_comb begin
  acc_d = acc_q; a_d = a_q; w_d = w_q;
  for (int i = 0; i < `N; i++) for (int j = 0; j < `N; j++) begin
   if (ld) w_d[i][j] = i == 0 ? w[j] : w_q[i-1][j];
   if (en) begin a_d[i][j] = j == 0 ? a[i] : a_q[i][j-1]; acc_d[i][j] = (clr ? 32'd0 : acc_q[i][j]) + a_q[i][j] * w_q[i][j]; end
  end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin acc_q <= '0; a_q <= '0; w_q <= '0; end else begin acc_q <= acc_d; a_q <= a_d; w_q <= w_d; end
 assign y = acc_q[r][c];
endmodule
