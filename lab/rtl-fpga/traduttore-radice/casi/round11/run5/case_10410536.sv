// input loop past inside <=
module case_10410536(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  always @(posedge dv) begin y <= $past(x); z <= $rose(t); end
  wire s = en; wire [3:0] w = d;
  wire a, b; assign b = s | a; assign a = sel & b; wire t = b; wire [3:0] x = {w[3:1], a};
  reg dv = 0; always @(posedge clk) dv <= ~dv;
  assign o = y; assign p = {z, s, w, t};
endmodule
