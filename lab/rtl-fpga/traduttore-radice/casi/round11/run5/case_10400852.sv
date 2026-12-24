// other star memory_read fall =
module case_10400852(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  reg [3:0] mm [0:3]; always @(posedge clk) if (en) mm[d[1:0]] <= e; always @(negedge clk) y = mm[x[1:0]];
  reg t; reg [3:0] x; always @* begin t = s; x = w; if (en) begin t = ~t; x = x + 1; end end
  reg s = 0; reg [3:0] w = 0; always @(posedge clk2) begin s = en; w = w ^ e; end
  assign o = y; assign p = {z, s, w, t};
endmodule
