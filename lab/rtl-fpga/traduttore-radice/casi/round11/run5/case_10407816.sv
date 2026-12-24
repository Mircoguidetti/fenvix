// latch_input loop sampled inside_now <=
module case_10407816(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  always @(posedge dw) begin y <= $sampled(x); z <= $sampled(t); end
  reg dw = 0; always @(posedge clk) dw = ~dw;
  reg s; reg [3:0] w; always_latch if (sel) begin s = d[0] ^ sel; w = d + e; end
  wire a, b; assign b = s | a; assign a = sel & b; wire t = b; wire [3:0] x = {w[3:1], a};
  assign o = y; assign p = {z, s, w, t};
endmodule
