// now wire iff_data clk2 <=
module case_10411511(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  reg s = 0; reg [3:0] w = 0; always @(posedge clk) begin s = sel; w = {w[2:0], en}; end
  always @(posedge clk2 iff t) y <= x;
  wire t = s & en; wire [3:0] x = w & e;
  assign o = y; assign p = {z, s, w, t};
endmodule
