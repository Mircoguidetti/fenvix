// reset vector past inside_now <=
module case_10404323(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  reg s = 0; reg [3:0] w = 0; always @(posedge clk or negedge rst_n) if (!rst_n) begin s = 0; w = 2; end else begin s = sel; w = {w[2:0], en}; end
  reg dw = 0; always @(posedge clk) dw = ~dw;
  always @(posedge dw) begin y <= $past(x); z <= $rose(t); end
  wire [3:0] k; assign k[0] = s; assign k[2] = k[1] ^ sel; assign k[3] = k[2] ^ w[0]; assign k[1] = k[0] ^ d[1]; wire t = k[2]; wire [3:0] x = k;
  assign o = y; assign p = {z, s, w, t};
endmodule
