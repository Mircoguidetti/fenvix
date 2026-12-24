// input loop sampled inside_now =
module case_10410529(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  reg dw = 0; always @(posedge clk) dw = ~dw;
  always @(posedge dw) begin y = $sampled(x); z = $sampled(t); end
  wire s = en; wire [3:0] w = d;
  wire a, b; assign b = s | a; assign a = sel & b; wire t = b; wire [3:0] x = {w[3:1], a};
  assign o = y; assign p = {z, s, w, t};
endmodule
