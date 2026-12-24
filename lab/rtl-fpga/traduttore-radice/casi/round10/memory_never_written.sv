// input star memory_write clk2 <=
module case_323(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  wire [3:0] y; reg z = 0;
  reg t; reg [3:0] x; always @* begin t = s; x = w; if (en) begin t = ~t; x = x + 1; end end
  reg [3:0] mm [0:3]; always @(posedge clk2) if (t) mm[x[1:0]] <= x ^ d; assign y = mm[e[1:0]];
  wire s = en; wire [3:0] w = d;
  assign o = y; assign p = {z, s, w, t};
endmodule
