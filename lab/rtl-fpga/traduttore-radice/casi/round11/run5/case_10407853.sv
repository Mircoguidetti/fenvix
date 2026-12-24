// latch_input loop memory_write inside_now <=
module case_10407853(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  wire [3:0] y; reg z = 0;
  reg dw = 0; always @(posedge clk) dw = ~dw;
  reg [3:0] mm [0:3]; always @(posedge dw) if (t) mm[x[1:0]] <= x ^ d; assign y = mm[e[1:0]];
  reg s; reg [3:0] w; always_latch if (sel) begin s = d[0] ^ sel; w = d; end
  wire a, b; assign b = s | a; assign a = sel & b; wire t = b; wire [3:0] x = {w[3:1], a};
  assign o = y; assign p = {z, s, w, t};
endmodule
