module bf(input i, output o); assign o = i; endmodule
module t(input clk, input rst_n, input a, input [3:0] x, output y, output logic k);
  parameter DBG = 0; wire ck; bf u(clk, ck); wire r; bf v(rst_n, r);
  logic r1 = 0; logic [1:0] l; logic yy; assign y = yy;
  always_ff @(posedge ck) k <= a;
  always @* begin yy = r1; if (DBG) yy = l[0]; end
  always @(posedge ck or negedge r) if (!r) r1 <= 1; else begin l <= x[1:0]; r1 <= r1 + 1; end
endmodule
