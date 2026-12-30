`ifndef N
`define N 32
`endif
module accu(input logic clk, rst_n, clr, en, input logic [`N-1:0][7:0] a, w, input logic [7:0] r, c, output logic [31:0] y, output logic [15:0] k);
 logic [31:0] acc_q [`N][`N], acc_d [`N][`N]; logic [15:0] cnt_q [`N][`N], cnt_d [`N][`N]; logic [`N-1:0][`N-1:0][7:0] a_q, w_q;
 always_comb begin
  acc_d = acc_q; cnt_d = cnt_q;
  for (int i = 0; i < `N; i++) for (int j = 0; j < `N; j++) begin
   if (clr) begin acc_d[i][j] = '0; cnt_d[i][j] = '0; end
   if (en) begin acc_d[i][j] = acc_d[i][j] + a_q[i][j] * w_q[i][j]; cnt_d[i][j] = cnt_d[i][j] + 16'd1; end
  end end
 always_ff @(posedge clk) begin acc_q <= acc_d; cnt_q <= cnt_d; for (int i = 0; i < `N; i++) for (int j = 0; j < `N; j++) begin a_q[i][j] <= j == 0 ? a[i] : a_q[i][j-1]; w_q[i][j] <= i == 0 ? w[j] : w_q[i-1][j]; end end
 assign y = acc_q[r][c]; assign k = cnt_q[r][c];
endmodule
