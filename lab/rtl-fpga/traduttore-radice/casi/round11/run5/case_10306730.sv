
module case_10306730(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [1:0] p);
  reg [5:0] q1 = 0; always @(posedge clk) if ($fell((~en)) | $stable(e)) q1 <= e;
  reg [5:0] t2; always @(posedge clk3 or negedge rst_n) if (!rst_n) t2 = 6'd63; else t2 = (((en ^ e[5]) & d[3]) ? t2 : d);
  reg [5:0] ram3 [0:7]; wire [2:0] ram3_a = (t2 ^ 6'd63); wire [2:0] ram3_b = (en ? e : d); wire [5:0] ram3_d = (t2[5] ? t2 : q1); wire [5:0] ram3_e = (e ^ 6'd5); reg [5:0] rd4;
  integer ram3_ia; always @(posedge clk2) begin if (q1[3]) for (ram3_ia = 0; ram3_ia < 3; ram3_ia = ram3_ia + 1) if (t2[ram3_ia]) ram3[ram3_a][ram3_ia * 2 +: 2] <= ram3_d[ram3_ia * 2 +: 2]; rd4 <= ram3[ram3_a]; end
  integer ram3_ib; always @(posedge clk) begin if (sel) for (ram3_ib = 0; ram3_ib < 3; ram3_ib = ram3_ib + 1) if (q1[ram3_ib]) ram3[ram3_b][ram3_ib * 2 +: 2] <= ram3_e[ram3_ib * 2 +: 2]; end
  reg [5:0] q5 = 0; always @(posedge clk2) if ($changed(e)) q5 <= (sel ? t2 : e);
  reg [5:0] q6 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) q6 <= 6'd5; else q6 <= $sampled((q5 | q1));
  always @(posedge clk) if (q6[5]) $display("%d", e);
  reg [5:0] q7;
  always @(posedge clk2) if (sel) q7 <= (d - q6);
  reg [5:0] q8;
  always @(posedge clk) if (sel) q8 <= q5; else q8 <= (q8 ^ t2);
  assign o = {q1, t2, rd4, q5, q6, q7, q8}; assign p = {en, sel};
endmodule
