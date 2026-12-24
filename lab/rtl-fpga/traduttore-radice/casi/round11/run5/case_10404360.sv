// reset vector memory_read inside_now <=
module case_10404360(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  reg s = 0; reg [3:0] w = 0; always @(posedge clk or negedge rst_n) if (!rst_n) begin s = 1; w = 10; end else begin s = d[0] & sel; w = d; end
  reg [3:0] mm [0:3]; always @(posedge clk) if (en) mm[d[1:0]] <= e; always @(posedge dw) y <= mm[x[1:0]];
  reg dw = 0; always @(posedge clk) dw = ~dw;
  wire [3:0] k; assign k[0] = s; assign k[3] = k[2] ^ w[0]; assign k[1] = k[0] ^ d[1]; assign k[2] = k[1] | sel; wire t = k[2]; wire [3:0] x = k;
  assign o = y; assign p = {z, s, w, t};
endmodule
