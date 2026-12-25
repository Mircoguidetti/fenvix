// latch_low loop data clk <=
module case_10406402(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  always @(posedge clk) if (t) y <= x + y;
  wire a, b; assign b = s | a; assign a = sel & b; wire t = b; wire [3:0] x = {w[3:1], a};
  reg s; reg [3:0] w; always_latch if (!clk) begin s = en; w = d ^ e; end
  assign o = y; assign p = {z, s, w, t};
endmodule
