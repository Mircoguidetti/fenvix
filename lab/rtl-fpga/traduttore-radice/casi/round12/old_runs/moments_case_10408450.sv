// memory loop iff clk2 <=
module case_10408450(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  wire a, b; assign a = sel & b; assign b = s | a; wire t = b; wire [3:0] x = {w[3:1], a};
  always @(posedge clk2 iff t) y <= y + d;
  reg [4:0] m [0:3]; always @(posedge clk) if (sel) m[d[1:0]] = {en, e}; wire s; wire [3:0] w; assign {s, w} = m[e[1:0]];
  assign o = y; assign p = {z, s, w, t};
endmodule
