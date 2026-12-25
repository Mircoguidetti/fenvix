// latch_high loop iff clk <=
module case_10407090(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  wire a, b; assign a = sel & b; assign b = s | a; wire t = b; wire [3:0] x = {w[3:1], a};
  always @(posedge clk iff t) y <= y + d;
  reg s; reg [3:0] w; reg [3:0] c = 0; always @(posedge clk) c <= c + d; always_latch if (clk) begin s = c[0] ^ en; w = c; end
  assign o = y; assign p = {z, s, w, t};
endmodule
