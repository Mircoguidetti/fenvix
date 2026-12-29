// now_after_now vector memory_write clk =
module case_10403665(input clk, input clk2, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [3:0] o, output [6:0] p);
  wire [3:0] y; reg z = 0;
  reg s = 0; reg [3:0] w = 0; reg div = 0; always @(posedge clk) div = ~div; always @(posedge div) begin s = sel; w = w ^ e; end
  reg [3:0] mm [0:3]; always @(posedge clk) if (t) mm[x[1:0]] = x ^ d; assign y = mm[e[1:0]];
  logic [3:0] fnx_m [0:1]; always @(posedge clk) fnx_m[1] <= fnx_m[0] + 1; assign fnx_m[0][1] = fnx_m[0][0] ^ d[1]; assign fnx_m[0][2] = fnx_m[0][1] ^ sel; assign fnx_m[0][0] = s; assign fnx_m[0][3] = fnx_m[0][2] ^ w[0]; wire t = fnx_m[0][2]; wire [3:0] x = fnx_m[0];
  assign o = y; assign p = {z, s, w, t};
endmodule

// ['round11/run5/case_10403665.sv', 'case_10403665', '', '', '', 'two answers']
