// memory loop past_reset fall <=
module case_10408508(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  always @(negedge clk or negedge rst_n) if (!rst_n) y <= 0; else if ($fell(t) | $changed(x)) y <= y + 1;
  wire a, b; assign b = s | a; assign a = sel & b; wire t = b; wire [3:0] x = {w[3:1], a};
  reg [4:0] m [0:3]; always @(posedge clk) if (sel) m[d[1:0]] <= {en, e}; wire s; wire [3:0] w; assign {s, w} = m[e[1:0]];
  assign o = y; assign p = {z, s, w, t};
endmodule
