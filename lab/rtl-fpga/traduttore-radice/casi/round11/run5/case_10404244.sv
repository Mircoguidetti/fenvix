// reset star memory_read clk2 =
module case_10404244(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  reg s = 0; reg [3:0] w = 0; always @(posedge clk or negedge rst_n) if (!rst_n) begin s = 0; w = 10; end else begin s = en; w = w + d; end
  reg [3:0] mm [0:3]; always @(posedge clk) if (en) mm[d[1:0]] <= e; always @(posedge clk2) y = mm[x[1:0]];
  reg t; reg [3:0] x; always @* begin t = s; x = w; if (en) begin t = ~t; x = x + 1; end end
  assign o = y; assign p = {z, s, w, t};
endmodule
