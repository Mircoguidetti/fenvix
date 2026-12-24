// memory module memory_read clk2 <=
module Path(input s, input [3:0] w, input sel, output t, output [3:0] x);
  /* verilator no_inline_module */
  assign t = s ^ sel; assign x = w + {3'd0, sel};
endmodule
module case_10408650(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  reg [3:0] mm [0:3]; always @(posedge clk) if (en) mm[d[1:0]] <= e; always @(posedge clk2) y <= mm[x[1:0]];
  reg [4:0] m [0:3]; always @(posedge clk) if (sel) m[d[1:0]] = {en, e}; wire s; wire [3:0] w; assign {s, w} = m[e[1:0]];
  wire t; wire [3:0] x; Path u0(s, w, sel, t, x);
  assign o = y; assign p = {z, s, w, t};
endmodule
