
module case_10101548(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [17:0] o, output [8:0] p);
  wire [3:0] k1;
  assign k1[0] = en ^ e[3];
  assign k1[3] = sel & k1[2];
  assign k1[2] = d[3] | k1[1];
  assign k1[1] = (en | sel) & k1[0];
  reg div2; always @(posedge clk or negedge rst_n) if (!rst_n) div2 <= 0; else div2 <= ~div2;
  reg [5:0] q3 = 6'd63;
  always @(posedge clk or negedge rst_n) if (!rst_n) q3 <= 6'h2a; else q3 <= (d - e);
  wire [3:0] k4;
  assign k4[2] = (d[0] | k1[3]) ^ k4[1];
  assign k4[3] = k1[3] | k4[2];
  assign k4[1] = (e[1] | (~div2)) & k4[0];
  assign k4[0] = sel ^ q3[3];
  reg [5:0] ram5 [0:3]; wire [2:0] ram5_a = (d ^ d); wire [2:0] ram5_b = (q3 ^ q3); wire [5:0] ram5_d = (e + q3); wire [5:0] ram5_e = (q3 & d); reg [5:0] rd6;
  integer ram5_ia; always @(posedge clk) begin if (d[3]) for (ram5_ia = 0; ram5_ia < 3; ram5_ia = ram5_ia + 1) if (q3[ram5_ia]) ram5[ram5_a][ram5_ia * 2 +: 2] <= ram5_d[ram5_ia * 2 +: 2]; rd6 <= ram5[ram5_a]; end
  integer ram5_ib; always @(posedge clk2) begin if (k4[3]) for (ram5_ib = 0; ram5_ib < 3; ram5_ib = ram5_ib + 1) if (q3[ram5_ib]) ram5[ram5_b][ram5_ib * 2 +: 2] <= ram5_e[ram5_ib * 2 +: 2]; end
  reg a7 = 0; always @(posedge clk2) a7 = ~a7;
  wire s8 = clk ^ k1[1];
  reg [5:0] q9 = 6'h2a;
  always @(posedge clk or negedge rst_n) if (!rst_n) q9 <= 6'd0; else if (div2) q9 <= (rd6 ^ e);
  assign o = {q3, rd6, q9}; assign p = {en, sel, k1[1], k1[3], div2, k4[1], k4[3], a7, s8};
endmodule
