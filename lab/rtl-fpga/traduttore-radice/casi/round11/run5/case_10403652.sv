// now_after_now vector past_reset clk2 =
module case_10403652(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) y = 0; else if ($fell(t) | $changed(x)) y = y + 1;
  wire [3:0] k; assign k[0] = s; assign k[3] = k[2] ^ w[0]; assign k[2] = k[1] | sel; assign k[1] = k[0] ^ d[1]; wire t = k[2]; wire [3:0] x = k;
  reg s = 0; reg [3:0] w = 0; reg div = 0; always @(posedge clk) div = ~div; always @(posedge div) begin s = en; w = w ^ e; end
  assign o = y; assign p = {z, s, w, t};
endmodule
