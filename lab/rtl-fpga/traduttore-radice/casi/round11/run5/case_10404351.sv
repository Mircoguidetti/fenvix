// reset vector memory_write inside_now =
module case_10404351(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  wire [3:0] y; reg z = 0;
  wire [3:0] k; assign k[2] = k[1] & sel; assign k[3] = k[2] ^ w[0]; assign k[0] = s; assign k[1] = k[0] ^ d[1]; wire t = k[2]; wire [3:0] x = k;
  reg [3:0] mm [0:3]; always @(posedge dw) if (t) mm[x[1:0]] = x ^ d; assign y = mm[e[1:0]];
  reg dw = 0; always @(posedge clk) dw = ~dw;
  reg s = 0; reg [3:0] w = 0; always @(posedge clk or negedge rst_n) if (!rst_n) begin s = 0; w = 0; end else begin s = ~s; w = w + d; end
  assign o = y; assign p = {z, s, w, t};
endmodule
