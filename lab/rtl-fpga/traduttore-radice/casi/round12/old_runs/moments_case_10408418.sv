// memory vector memory_write inside_now <=
module case_10408418(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  wire [3:0] y; reg z = 0;
  wire [3:0] k; assign k[0] = s; assign k[1] = k[0] ^ d[1]; assign k[2] = k[1] & sel; assign k[3] = k[2] ^ w[0]; wire t = k[2]; wire [3:0] x = k;
  reg [3:0] mm [0:3]; always @(posedge dw) if (t) mm[x[1:0]] <= x ^ d; assign y = mm[e[1:0]];
  reg [4:0] m [0:3]; always @(posedge clk) if (sel) m[d[1:0]] = {en, e}; wire s; wire [3:0] w; assign {s, w} = m[e[1:0]];
  reg dw = 0; always @(posedge clk) dw = ~dw;
  assign o = y; assign p = {z, s, w, t};
endmodule
