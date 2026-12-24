module Mu4(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'h2a; end assign y = q; assign k = n[1];
endmodule
module case_10313061(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [2:0] p);
  function [5:0] t1(input [5:0] x); case (x) 0: t1 = 6'h2a; 1: t1 = 6'd5; 2: t1 = 6'd0; 3: t1 = 6'd63; 4: t1 = 6'd63; 5: t1 = 6'd0; default: t1 = 0; endcase endfunction
  reg [5:0] q2; always @(posedge clk) q2 <= t1((d) / e);
  localparam q3_on = 0; reg [5:0] q3 = 6'd63;
  reg [5:0] q3_m [0:3]; always @(posedge clk) if (q3_on && en) q3_m[d[1:0]] <= d; always @* q3 = q3_m[d[1:0]];
  wire [5:0] u4_y; wire u4_k; Mu4 u4(.c(clk), .x(q2), .y(u4_y), .k(u4_k));
  reg [5:0] q5 = 6'd5;
  always @(negedge clk2 or negedge rst_n) if (!rst_n) q5 <= 6'h2a; else q5 <= (u4_k ? q5 : q3);
  reg [5:0] z6; always @(posedge clk) if (sel) z6 <= (q3 ^ e); else z6 = (q3 | 6'd63);
  reg [5:0] q7 = 6'd0;
  always @(negedge clk2 or negedge rst_n) if (!rst_n) q7 <= 6'd63; else q7 <= (z6 + u4_y);
  assign o = {q2, q3, u4_y, q5, z6, q7}; assign p = {en, sel, u4_k};
endmodule
