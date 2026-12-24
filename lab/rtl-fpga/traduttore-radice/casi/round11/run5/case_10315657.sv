
module case_10315657(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [4:0] p);
  reg [5:0] q1 = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) q1 <= 6'd5; else q1 <= $past((e - 6'd63));
  reg [5:0] q2 = 5, q3 = 9; always @(posedge clk) if (sel) {q2, q3} <= {q3, q2}; else {q2[2:0], q3} <= {q3[4:2], (e & 6'd0)};
  reg [5:0] q4 = 6'd0;
  always @(posedge clk2) if ((q2[5] ^ q1[0])) q4 <= (q4 - 6'd0);
  reg [5:0] t5 [0:7]; integer t5_i; always @(posedge clk or negedge rst_n) if (!rst_n) for (t5_i = 0; t5_i < 8; t5_i = t5_i + 1) t5[t5_i] <= t5_i * 9; else t5[(e / 9) & 7] <= e;
  wire [5:0] q6 = t5[(((((~en) ^ e[2]) ? q1 : q1)) / 7) % 6];
  wire h7, h8;
  assign h7 = en & h8;
  assign h8 = sel | h7;
  reg [5:0] ram9 [0:7]; wire [2:0] ram9_a = q3; wire [2:0] ram9_b = (q1[2] ? q1 : q1); wire [5:0] ram9_d = (q6 | q6); wire [5:0] ram9_e = (e & d); reg [5:0] rd10;
  integer ram9_ia; always @(posedge clk2) begin if (h8) for (ram9_ia = 0; ram9_ia < 3; ram9_ia = ram9_ia + 1) if (q6[ram9_ia]) ram9[ram9_a][ram9_ia * 2 +: 2] <= ram9_d[ram9_ia * 2 +: 2]; rd10 <= ram9[ram9_a]; end
  integer ram9_ib; always @(posedge clk) begin if (h8) for (ram9_ib = 0; ram9_ib < 3; ram9_ib = ram9_ib + 1) if (q3[ram9_ib]) ram9[ram9_b][ram9_ib * 2 +: 2] <= ram9_e[ram9_ib * 2 +: 2]; end
  reg div11; always @(posedge clk2 or negedge rst_n) if (!rst_n) div11 <= 0; else div11 <= ~div11;
  reg [5:0] q12 = 6'd0;
  always @(negedge clk) q12 <= ((q6[1] | div11) ? e : q1);
  assign o = {q1, q2, q3, q4, q6, rd10, q12}; assign p = {en, sel, h7, h8, div11};
endmodule
