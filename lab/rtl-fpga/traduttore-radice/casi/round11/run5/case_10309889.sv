module Mu2(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd0; end assign y = q; assign k = n[1];
endmodule
interface Mu3(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'd0; end
endinterface
module case_10309889(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [5:0] p);
  reg f1; always @(posedge clk2 or negedge rst_n) if (!rst_n) f1 <= 0; else f1 <= sel;
  wire [5:0] u2_y; wire u2_k; Mu2 u2(.c(clk), .x(e), .y(u2_y), .k(u2_k));
  Mu3 u3(.c(clk), .x(e)); wire [5:0] u3_y = u3.q; wire u3_k = u3.n[1];
  reg [5:0] q4 = 0; always @(posedge clk2) if ($changed(u2_y)) q4 <= (e & 6'd5);
  reg [1:0] r5_s; always @(posedge clk2 or negedge rst_n) if (!rst_n) r5_s <= 0; else r5_s <= {r5_s[0], 1'b1}; wire r5 = r5_s[1];
  reg f6 = 0; always @(posedge clk2) f6 <= u3_k;
  reg [5:0] q7 = 0; always @(posedge clk) q7 <= $past((e & d), 2);
  reg [5:0] q8;
  always @(posedge clk) if (u3_y[3]) q8 <= (q4 - 6'd0);
  assign o = {u2_y, u3_y, q4, q7, q8}; assign p = {en, sel, f1, u2_k, u3_k, f6};
endmodule
