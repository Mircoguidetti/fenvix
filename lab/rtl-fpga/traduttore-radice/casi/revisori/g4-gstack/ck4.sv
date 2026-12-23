module t(input logic clk, input logic rst_n, input a, input [3:0] x, output y, output logic k);
  parameter DBG = 0; logic r1 = 0; logic [1:0] l; logic yy; assign y = yy;
  always_ff @(negedge clk) k <= a;
  always @* begin yy = r1; if (DBG) yy = l[0]; end
  always_ff @(negedge clk or negedge rst_n) if (!rst_n) r1 <= 1; else begin l <= x[1:0]; r1 <= r1 + 1; end
endmodule
