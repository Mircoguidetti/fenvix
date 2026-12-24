module Mu5(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'h2a; end assign y = q; assign k = n[1];
endmodule
interface Mu8(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd0; end
endinterface
module case_10306070(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [4:0] p);
  wire [5:0] t1 [0:7]; assign t1[0] = e; assign t1[1] = e; assign t1[2] = e; assign t1[3] = e; assign t1[4] = e; assign t1[5] = d; assign t1[6] = e; assign t1[7] = e;
  reg [5:0] q2; always @(posedge clk2) q2 <= t1[((d) / e) & 7];
  reg a3 = 0; reg [5:0] q4; always @(posedge clk) begin a3 = sel; q4 <= (e + 6'd5); end
  wire [5:0] u5_y; wire u5_k; Mu5 u5(.c(clk), .x(q2), .y(u5_y), .k(u5_k));
  reg [5:0] q6 = 5, q7 = 9; always @(posedge clk2) if (u5_k) {q6, q7} <= {q7, q6}; else {q6[2:0], q7} <= {q7[4:2], (a3 ? q4 : u5_y)};
  Mu8 u8(.c(clk), .x(d)); wire [5:0] u8_y = u8.q; wire u8_k = u8.n[1];
  reg [5:0] q9;
  always @(posedge clk or negedge rst_n) if (!rst_n) q9 <= 6'd63; else q9 <= (q2 & q6);
  assign o = {q2, q4, u5_y, q6, q7, u8_y, q9}; assign p = {en, sel, a3, u5_k, u8_k};
endmodule
