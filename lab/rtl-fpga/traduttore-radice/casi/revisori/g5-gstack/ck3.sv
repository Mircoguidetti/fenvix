module bf(input i, output o); assign o = i; endmodule
module t(input clk, input rst, input a, input [3:0] x, output y, output logic k);
  parameter DBG = 0; wire ck; bf u(clk, ck);
  logic r1 = 0; logic [1:0] l; logic yy; assign y = yy;
  always_ff @(posedge ck) k <= a;
  always @* begin yy = r1; if (DBG) yy = l[0]; end
  always @(posedge ck or posedge rst) if (rst) r1 <= 1; else begin l <= x[1:0]; r1 <= r1 + 1; end
endmodule
