// other module iff_data clk <=
module Path(input s, input [3:0] w, input sel, output t, output [3:0] x);
  /* verilator no_inline_module */
  assign t = s ^ sel; assign x = w + {3'd0, sel};
endmodule
module case_10401111(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  wire t; wire [3:0] x; Path u0(s, w, sel, t, x);
  always @(posedge clk iff t) y <= x;
  reg s = 0; reg [3:0] w = 0; always @(posedge clk2) begin s = s ^ en; w = e; end
  assign o = y; assign p = {z, s, w, t};
endmodule
