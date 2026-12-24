// other module data fall =
module Path(input s, input [3:0] w, input sel, output t, output [3:0] x);
  /* verilator no_inline_module */
  assign t = s ^ sel; assign x = w + {3'd0, sel};
endmodule
module case_10401094(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  reg s = 0; reg [3:0] w = 0; always @(posedge clk2) begin s = d[0] & sel; w = e; end
  always @(negedge clk) if (t) y = x + y;
  wire t; wire [3:0] x; Path u0(s, w, sel, t, x);
  assign o = y; assign p = {z, s, w, t};
endmodule
