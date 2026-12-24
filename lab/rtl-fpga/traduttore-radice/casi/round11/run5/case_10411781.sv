// now vector past inside_now <=
module case_10411781(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  always @(posedge dw) begin y <= $past(x); z <= $rose(t); end
  wire [3:0] k; assign k[1] = k[0] ^ d[1]; assign k[0] = s; assign k[2] = k[1] | sel; assign k[3] = k[2] ^ w[0]; wire t = k[2]; wire [3:0] x = k;
  reg s = 0; reg [3:0] w = 0; always @(posedge clk) begin s = s ^ en; w = d; end
  reg dw = 0; always @(posedge clk) dw = ~dw;
  assign o = y; assign p = {z, s, w, t};
endmodule
