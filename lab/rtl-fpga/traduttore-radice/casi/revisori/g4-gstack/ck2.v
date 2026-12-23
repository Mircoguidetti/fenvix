module t(input clk, input rst, input a, input [3:0] x, output y, output reg k);
  parameter DBG = 0; reg ck; always @* ck = clk;
  reg r1 = 0; reg [1:0] l; reg yy; assign y = yy;
  always @(posedge ck) k <= a;
  always @* begin yy = r1; if (DBG) yy = l[0]; end
  always @(posedge ck or posedge rst) if (rst) r1 <= 1; else begin l <= x[1:0]; r1 <= r1 + 1; end
endmodule
