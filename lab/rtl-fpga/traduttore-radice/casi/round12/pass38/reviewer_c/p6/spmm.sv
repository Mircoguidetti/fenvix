module spmm(input logic clk, rst_n, input logic st, input logic [15:0] ma, mb, input logic [15:0][7:0] va, vb, output logic busy, output logic v, output logic [3:0] ix, output logic signed [15:0] pr, output logic [4:0] n, output logic signed [31:0] acc);
  logic [15:0] m, a, b; logic [15:0][7:0] x, y; function automatic logic [4:0] pc(input logic [15:0] t, input logic [3:0] k); pc = 0; for (int i=0;i<16;i++) if (i < k) pc += t[i]; endfunction
  always_comb begin ix = '0; for (int i=15;i>=0;i--) if (m[i]) ix = 4'(i); end assign v = |m; assign busy = |m; assign pr = $signed(x[4'(pc(a,ix))]) * $signed(y[4'(pc(b,ix))]);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin m <= '0; acc <= '0; n <= '0; a <= 0; b <= 0; end else if (st && !busy) begin m <= ma & mb; a <= ma; b <= mb; x <= va; y <= vb; acc <= '0; n <= 5'($countones(ma & mb)); end else if (v) begin m[ix] <= 1'b0; acc <= acc + pr; end
endmodule
