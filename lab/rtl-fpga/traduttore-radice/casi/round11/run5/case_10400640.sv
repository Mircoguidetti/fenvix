// other wire data clk =
module case_10400640(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  always @(posedge clk) if (t) y = x + y;
  reg s = 0; reg [3:0] w = 0; always @(posedge clk2) begin s = s ^ en; w = w ^ e; end
  wire t = s | en; wire [3:0] x = w & e;
  assign o = y; assign p = {z, s, w, t};
endmodule
