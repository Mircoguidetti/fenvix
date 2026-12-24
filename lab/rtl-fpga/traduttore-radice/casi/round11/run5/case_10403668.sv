// now_after_now vector memory_write clk2 <=
module case_10403668(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  wire [3:0] y; reg z = 0;
  wire [3:0] k; assign k[3] = k[2] ^ w[0]; assign k[1] = k[0] ^ d[1]; assign k[2] = k[1] & sel; assign k[0] = s; wire t = k[2]; wire [3:0] x = k;
  reg s = 0; reg [3:0] w = 0; reg div = 0; always @(posedge clk) div = ~div; always @(posedge div) begin s = sel; w = w ^ e; end
  reg [3:0] mm [0:3]; always @(posedge clk2) if (t) mm[x[1:0]] <= x ^ d; assign y = mm[e[1:0]];
  assign o = y; assign p = {z, s, w, t};
endmodule
