// latch_high loop sampled inside <=
module case_10407136(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  always @(posedge dv) begin y <= $sampled(x); z <= $sampled(t); end
  reg s; reg [3:0] w; reg [3:0] c = 0; always @(posedge clk) c <= c + d; always_latch if (clk) begin s = c[0] ^ en; w = c; end
  reg dv = 0; always @(posedge clk) dv <= ~dv;
  wire a, b; assign b = s | a; assign a = sel & b; wire t = b; wire [3:0] x = {w[3:1], a};
  assign o = y; assign p = {z, s, w, t};
endmodule
