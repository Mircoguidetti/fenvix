// input loop memory_write inside =
module case_10410564(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  wire [3:0] y; reg z = 0;
  reg [3:0] mm [0:3]; always @(posedge dv) if (t) mm[x[1:0]] = x ^ d; assign y = mm[e[1:0]];
  reg dv = 0; always @(posedge clk) dv <= ~dv;
  wire s = en; wire [3:0] w = d;
  wire a, b; assign b = s | a; assign a = sel & b; wire t = b; wire [3:0] x = {w[3:1], a};
  assign o = y; assign p = {z, s, w, t};
endmodule
