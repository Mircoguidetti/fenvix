// memory loop memory_write fall <=
module case_10408525(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  wire [3:0] y; reg z = 0;
  reg [3:0] mm [0:3]; always @(negedge clk) if (t) mm[x[1:0]] <= x ^ d; assign y = mm[e[1:0]];
  wire a, b; assign b = s | a; assign a = sel & b; wire t = b; wire [3:0] x = {w[3:1], a};
  reg [4:0] m [0:3]; always @(posedge clk) if (sel) m[d[1:0]] <= {en, e}; wire s; wire [3:0] w; assign {s, w} = m[e[1:0]];
  assign o = y; assign p = {z, s, w, t};
endmodule
