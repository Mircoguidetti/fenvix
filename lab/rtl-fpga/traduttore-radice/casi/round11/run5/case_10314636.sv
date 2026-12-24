interface Mu7(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd63; end
endinterface
module case_10314636(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [3:0] p);
  reg [5:0] q1 = 0; always @(posedge clk) q1 <= $past((e | 6'h2a), 2);
  wire [5:0] w2 = (d & q1);
  always @(posedge clk2) if ((en & (~en))) $display("%d", e);
  reg [5:0] q3;
  always @(posedge clk or negedge rst_n) if (!rst_n) q3 <= 6'd0; else if (en) q3 <= (w2 | 6'd63);
  reg [5:0] q4;
  always @(posedge clk2) if (!rst_n) q4 <= 6'h2a; else q4 <= (q4 - q1);
  reg [5:0] ram5 [0:7]; wire [2:0] ram5_a = (w2 ^ q1); wire [2:0] ram5_b = (e + q1); wire [5:0] ram5_d = q1; wire [5:0] ram5_e = (d - 6'd63); reg [5:0] rd6;
  integer ram5_ia; always @(posedge clk) begin if ((en | (~sel))) for (ram5_ia = 0; ram5_ia < 3; ram5_ia = ram5_ia + 1) if (d[ram5_ia]) ram5[ram5_a][ram5_ia * 2 +: 2] <= ram5_d[ram5_ia * 2 +: 2]; rd6 <= ram5[ram5_a]; end
  integer ram5_ib; always @(posedge clk2) begin if (q1[3]) for (ram5_ib = 0; ram5_ib < 3; ram5_ib = ram5_ib + 1) if (e[ram5_ib]) ram5[ram5_b][ram5_ib * 2 +: 2] <= ram5_e[ram5_ib * 2 +: 2]; end
  Mu7 u7(.c(clk), .x(q1)); wire [5:0] u7_y = u7.q; wire u7_k = u7.n[1];
  reg f8 = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) f8 <= 1; else f8 <= sel;
  reg [5:0] q9;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q9 <= 6'd0; else q9 <= (u7_k ? q9 : w2);
  assign o = {q1, w2, q3, q4, rd6, u7_y, q9}; assign p = {en, sel, u7_k, f8};
endmodule
