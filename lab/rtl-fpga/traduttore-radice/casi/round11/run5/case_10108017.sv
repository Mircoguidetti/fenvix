module Mu4(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'h2a; end assign y = q; assign k = n[1];
endmodule
module case_10108017(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [6:0] p);
  wire h1, h2;
  assign h2 = en | h1;
  assign h1 = (sel ^ (en & en)) & h2;
  wire [3:0] k3;
  assign k3[0] = en & (~h1);
  assign k3[3] = e[4] | k3[2];
  assign k3[1] = sel | k3[0];
  assign k3[2] = e[2] ^ k3[1];
  wire [5:0] u4_y; wire u4_k; Mu4 u4(.c(clk2), .x(d), .y(u4_y), .k(u4_k));
  reg [5:0] q5;
  always @(posedge clk2) q5 <= (d + d);
  reg [5:0] q6;
  always @(posedge clk or negedge rst_n) if (!rst_n) q6 <= 6'd5; else if (k3[1]) q6 <= e; else q6 <= (d & 6'd0);
  reg [5:0] q7;
  always @(posedge clk2) if (!rst_n) q7 <= 6'h2a; else if (k3[3]) q7 <= (e[3] ? q5 : e);
  assign o = {u4_y, q5, q6, q7}; assign p = {en, sel, h1, h2, k3[1], k3[3], u4_k};
endmodule
