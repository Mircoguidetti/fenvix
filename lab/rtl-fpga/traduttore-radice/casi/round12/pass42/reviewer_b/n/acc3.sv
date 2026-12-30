`ifndef N
`define N 32
`endif
// una griglia N x N di accumulatori con saturazione, un solo vettore a 32 bit, stato prossimo in always_comb
module accsat(input logic clk, rst_n, clr, en, input logic [`N-1:0][7:0] a, w, input logic [7:0] r, c, output logic signed [31:0] y);
 logic signed [`N-1:0][`N-1:0][31:0] acc_q, acc_d;
 always_comb begin
  acc_d = acc_q;
  for (int i = 0; i < `N; i++) for (int j = 0; j < `N; j++) begin
   if (clr) acc_d[i][j] = '0;
   if (en) acc_d[i][j] = acc_d[i][j] + 32'(a[i] * w[j]);
   if (acc_d[i][j] > 32'h7fffff) acc_d[i][j] = 32'h7fffff;
  end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) acc_q <= '0; else acc_q <= acc_d;
 assign y = acc_q[r][c];
endmodule
