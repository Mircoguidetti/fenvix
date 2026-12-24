// memory vector past inside_now =
module case_10408392(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  wire [3:0] k; assign k[2] = k[1] & sel; assign k[3] = k[2] ^ w[0]; assign k[0] = s; assign k[1] = k[0] ^ d[1]; wire t = k[2]; wire [3:0] x = k;
  always @(posedge dw) begin y = $past(x); z = $rose(t); end
  reg dw = 0; always @(posedge clk) dw = ~dw;
  reg [4:0] m [0:3]; always @(posedge clk) if (sel) m[d[1:0]] = {en, e}; wire s; wire [3:0] w; assign {s, w} = m[e[1:0]];
  assign o = y; assign p = {z, s, w, t};
endmodule
