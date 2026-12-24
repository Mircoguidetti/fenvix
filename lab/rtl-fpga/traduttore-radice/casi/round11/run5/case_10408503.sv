// memory loop past inside =
module case_10408503(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  always @(posedge dv) begin y = $past(x); z = $rose(t); end
  reg [4:0] m [0:3]; always @(posedge clk) if (sel) m[d[1:0]] <= {en, e}; wire s; wire [3:0] w; assign {s, w} = m[e[1:0]];
  wire a, b; assign b = s | a; assign a = sel & b; wire t = b; wire [3:0] x = {w[3:1], a};
  reg dv = 0; always @(posedge clk) dv <= ~dv;
  assign o = y; assign p = {z, s, w, t};
endmodule
