// now module memory_read clk2 =
module Path(input s, input [3:0] w, input sel, output t, output [3:0] x);
  /* verilator no_inline_module */
  assign t = s ^ sel; assign x = w + {3'd0, sel};
endmodule
module case_10412041(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  reg [3:0] mm [0:3]; always @(posedge clk) if (en) mm[d[1:0]] <= e; always @(posedge clk2) y = mm[x[1:0]];
  wire t; wire [3:0] x; Path u0(s, w, sel, t, x);
  reg s = 0; reg [3:0] w = 0; always @(posedge clk) begin s = s ^ en; w = e; end
  assign o = y; assign p = {z, s, w, t};
endmodule
