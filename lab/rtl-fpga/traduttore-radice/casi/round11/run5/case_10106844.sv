interface Mu8(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'd5; end
endinterface
module case_10106844(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [4:0] p);
  reg [5:0] q1;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q1 <= 6'd63; else q1 <= (d + 6'd5);
  wire [5:0] w2 = (d + q1);
  wire r3 = rst_n & en;
  reg [5:0] q4;
  always @(posedge clk or negedge rst_n) if (!rst_n) q4 <= 6'h2a; else if (!rst_n) q4 <= 6'd63; else if ((en | q1[5])) q4 <= (w2 ^ d);
  reg [5:0] ram5 [0:3]; wire [2:0] ram5_a = e; wire [2:0] ram5_b = (e ^ 6'd0); wire [5:0] ram5_d = (d - q1); wire [5:0] ram5_e = (d & 6'd0); reg [5:0] rd6;
  integer ram5_ia; always @(posedge clk2) begin if (en) for (ram5_ia = 0; ram5_ia < 3; ram5_ia = ram5_ia + 1) if (e[ram5_ia]) ram5[ram5_a][ram5_ia * 2 +: 2] <= ram5_d[ram5_ia * 2 +: 2]; rd6 <= ram5[ram5_a]; end
  integer ram5_ib; always @(posedge clk) begin if ((~sel)) for (ram5_ib = 0; ram5_ib < 3; ram5_ib = ram5_ib + 1) if (e[ram5_ib]) ram5[ram5_b][ram5_ib * 2 +: 2] <= ram5_e[ram5_ib * 2 +: 2]; end
  wire [3:0] k7;
  assign k7[3] = ((~sel) ^ sel) & k7[2];
  assign k7[2] = sel & k7[1];
  assign k7[1] = (~sel) ^ k7[0];
  assign k7[0] = sel | en;
  Mu8 u8(.c(clk), .x(w2)); wire [5:0] u8_y = u8.q; wire u8_k = u8.n[1];
  reg [5:0] q9;
  always @(posedge clk) q9 <= q9;
  assign o = {q1, w2, q4, rd6, u8_y, q9}; assign p = {en, sel, k7[1], k7[3], u8_k};
endmodule
