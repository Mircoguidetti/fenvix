module Mu4(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd5; end assign y = q; assign k = n[1];
endmodule
module case_10305799(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [3:0] p);
  reg [5:0] ram1 [0:3]; wire [2:0] ram1_a = (d[2] ? d : e); wire [2:0] ram1_b = (e & 6'd63); wire [5:0] ram1_d = (d ^ 6'd0); wire [5:0] ram1_e = (e + e); reg [5:0] rd2;
  integer ram1_ia; always @(posedge clk) begin if (sel) for (ram1_ia = 0; ram1_ia < 3; ram1_ia = ram1_ia + 1) if (e[ram1_ia]) ram1[ram1_a][ram1_ia * 2 +: 2] <= ram1_d[ram1_ia * 2 +: 2]; rd2 <= ram1[ram1_a]; end
  integer ram1_ib; always @(posedge clk2) begin if (e[1]) for (ram1_ib = 0; ram1_ib < 3; ram1_ib = ram1_ib + 1) if (d[ram1_ib]) ram1[ram1_b][ram1_ib * 2 +: 2] <= ram1_e[ram1_ib * 2 +: 2]; end
  reg f3; always @(posedge clk2 or negedge rst_n) if (!rst_n) f3 <= 0; else f3 <= (sel & e[5]);
  wire [5:0] u4_y; wire u4_k; Mu4 u4(.c(clk2), .x(e), .y(u4_y), .k(u4_k));
  reg [5:0] q5;
  always_ff @(posedge clk iff (~sel)) q5 <= (q5 ^ 6'd0);
  localparam q6_on = 0; reg [5:0] q6 = 6'h2a;
  reg [5:0] q6_m [0:3]; always @(posedge clk) if (q6_on && (~u4_k)) q6_m[d[1:0]] <= (d - e); always @* q6 = q6_m[u4_y[1:0]];
  reg [5:0] q7 = 6'd5;
  always @(posedge clk) if (rd2[4]) q7 <= ((en & d[0]) ? u4_y : rd2);
  assign o = {rd2, u4_y, q5, q6, q7}; assign p = {en, sel, f3, u4_k};
endmodule
