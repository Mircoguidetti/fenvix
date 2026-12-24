// latch_high loop memory_write inside <=
module case_10407173(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  wire [3:0] y; reg z = 0;
  reg [3:0] mm [0:3]; always @(posedge dv) if (t) mm[x[1:0]] <= x ^ d; assign y = mm[e[1:0]];
  wire a, b; assign b = s | a; assign a = sel & b; wire t = b; wire [3:0] x = {w[3:1], a};
  reg s; reg [3:0] w; reg [3:0] c = 0; always @(posedge clk) c <= c + d; always_latch if (clk) begin s = c[0] ^ en; w = c; end
  reg dv = 0; always @(posedge clk) dv <= ~dv;
  assign o = y; assign p = {z, s, w, t};
endmodule
