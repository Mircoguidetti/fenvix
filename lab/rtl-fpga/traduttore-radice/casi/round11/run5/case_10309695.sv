
module case_10309695(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [5:0] p);
  reg [5:0] ram1 [0:7]; wire [2:0] ram1_a = d; wire [2:0] ram1_b = e; wire [5:0] ram1_d = (sel ? e : d); wire [5:0] ram1_e = (d | 6'd63); reg [5:0] rd2;
  integer ram1_ia; always @(posedge clk) begin if (sel) for (ram1_ia = 0; ram1_ia < 3; ram1_ia = ram1_ia + 1) if (d[ram1_ia]) ram1[ram1_a][ram1_ia * 2 +: 2] <= ram1_d[ram1_ia * 2 +: 2]; rd2 <= ram1[ram1_a]; end
  integer ram1_ib; always @(posedge clk3) begin if (d[4]) for (ram1_ib = 0; ram1_ib < 3; ram1_ib = ram1_ib + 1) if (d[ram1_ib]) ram1[ram1_b][ram1_ib * 2 +: 2] <= ram1_e[ram1_ib * 2 +: 2]; end
  reg [5:0] q3 = 6'd5;
  always @(negedge clk) q3 <= (q3 + 6'd0);
  reg [5:0] q4;
  always @(posedge clk3 or negedge rst_n) if (!rst_n) q4 <= d; else q4 <= d;
  localparam [5:0] t5 [0:7] = '{6'd0, 6'd63, 6'd63, 6'd63, 6'd63, 6'd0, 6'd0, 6'd63};
  wire [5:0] q6 = t5[(((d ^ 6'd5)) / 8) & 7];
  wire h7, h8;
  assign h8 = ((~sel) ^ en) | h7;
  assign h7 = d[2] & h8;
  reg [5:0] \q9//x ; always @(posedge clk) \q9//x  <= q3;
  reg [5:0] q10;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q10 <= 6'd63; else if (!rst_n) q10 <= 6'd63; else if ((h7 ^ d[4])) q10 <= (d ^ \q9//x ); else q10 <= q10;
  wire [3:0] k11;
  assign k11[3] = sel | k11[2];
  assign k11[2] = en | k11[1];
  assign k11[1] = (h8 & h8) | k11[0];
  assign k11[0] = e[2] | sel;
  reg [5:0] q12;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q12 <= rd2; else if (((~sel) ^ h7)) q12 <= (q12 - d); else q12 <= q3;
  assign o = {rd2, q3, q4, q6, \q9//x , q10, q12}; assign p = {en, sel, h7, h8, k11[1], k11[3]};
endmodule
