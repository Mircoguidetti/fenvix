// reset vector data inside_now =
module case_10404264(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  reg [3:0] y = 0; reg z = 0;
  always @(posedge dw) if (t) y = x + y;
  reg dw = 0; always @(posedge clk) dw = ~dw;
  reg s = 0; reg [3:0] w = 0; always @(posedge clk or negedge rst_n) if (!rst_n) begin s = 0; w = 12; end else begin s = en; w = w ^ e; end
  logic [3:0] fnx_m [0:1]; always @(posedge clk) fnx_m[1] <= fnx_m[0] + 1; assign fnx_m[0][2] = fnx_m[0][1] | sel; assign fnx_m[0][3] = fnx_m[0][2] ^ w[0]; assign fnx_m[0][0] = s; assign fnx_m[0][1] = fnx_m[0][0] ^ d[1]; wire t = fnx_m[0][2]; wire [3:0] x = fnx_m[0];
  assign o = y; assign p = {z, s, w, t};
endmodule
