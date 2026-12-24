module Mu7(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd63; end assign y = q; assign k = n[1];
endmodule
module case_10021087(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [4:0] p);
  reg [5:0] ram1 [0:3]; wire [2:0] ram1_a = (d - 6'h2a); wire [2:0] ram1_b = (en ? d : d); wire [5:0] ram1_d = d; wire [5:0] ram1_e = ((d[5] | e[2]) ? d : e); reg [5:0] rd2;
  integer ram1_ia; always @(posedge clk2) begin if (en) for (ram1_ia = 0; ram1_ia < 3; ram1_ia = ram1_ia + 1) if (d[ram1_ia]) ram1[ram1_a][ram1_ia * 2 +: 2] <= ram1_d[ram1_ia * 2 +: 2]; rd2 <= ram1[ram1_a]; end
  integer ram1_ib; always @(posedge clk) begin if (en) for (ram1_ib = 0; ram1_ib < 3; ram1_ib = ram1_ib + 1) if (d[ram1_ib]) ram1[ram1_b][ram1_ib * 2 +: 2] <= ram1_e[ram1_ib * 2 +: 2]; end
  wire h3, h4;
  assign h4 = sel | h3;
  assign h3 = en & h4;
  reg [5:0] ram5 [0:3]; wire [2:0] ram5_a = (d & 6'd0); wire [2:0] ram5_b = (d ^ 6'd5); wire [5:0] ram5_d = d; wire [5:0] ram5_e = (rd2 ^ 6'h2a); reg [5:0] rd6;
  integer ram5_ia; always @(posedge clk) begin if (sel) for (ram5_ia = 0; ram5_ia < 3; ram5_ia = ram5_ia + 1) if (e[ram5_ia]) ram5[ram5_a][ram5_ia * 2 +: 2] <= ram5_d[ram5_ia * 2 +: 2]; rd6 <= ram5[ram5_a]; end
  integer ram5_ib; always @(posedge clk2) begin if (h3) for (ram5_ib = 0; ram5_ib < 3; ram5_ib = ram5_ib + 1) if (e[ram5_ib]) ram5[ram5_b][ram5_ib * 2 +: 2] <= ram5_e[ram5_ib * 2 +: 2]; end
  wire [5:0] u7_y; wire u7_k; Mu7 u7(.c(clk), .x(e), .y(u7_y), .k(u7_k));
  reg hold9; always @(negedge clk) hold9 <= h4; wire gclk8 = clk & hold9;
  reg [5:0] q10;
  always @(negedge clk2 or negedge rst_n) if (!rst_n) q10 <= rd2; else q10 <= (h3 ? q10 : u7_y);
  reg [5:0] q11;
  always @(posedge clk or negedge rst_n) if (!rst_n) q11 <= 6'd63; else if (rd6[3]) q11 <= (d ^ e);
  assign o = {rd2, rd6, u7_y, q10, q11}; assign p = {en, sel, h3, h4, u7_k};
endmodule
