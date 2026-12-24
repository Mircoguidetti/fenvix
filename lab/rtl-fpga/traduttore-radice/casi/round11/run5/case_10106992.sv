
module case_10106992(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [3:0] p);
  reg a1 = 0; reg [5:0] q2; always @(posedge clk) begin a1 = e[1]; q2 <= (e | 6'd0); end
  reg [5:0] q3 = 6'd0;
  always @(posedge clk or negedge rst_n) if (!rst_n) q3 <= 6'd63; else if (!rst_n) q3 <= 6'h2a; else if (e[4]) q3 <= (q3 ^ d);
  reg [5:0] q4;
  always @(negedge clk2 or negedge rst_n) if (!rst_n) q4 <= 6'h2a; else q4 <= q4;
  reg [5:0] l5; always_latch if (!sel) l5 = (q3 & q4);
  reg [5:0] ram6 [0:7]; wire [2:0] ram6_a = (q2 | 6'd0); wire [2:0] ram6_b = (d ^ l5); wire [5:0] ram6_d = (e | l5); wire [5:0] ram6_e = (d ^ e); reg [5:0] rd7;
  integer ram6_ia; always @(posedge clk2) begin if (en) for (ram6_ia = 0; ram6_ia < 3; ram6_ia = ram6_ia + 1) if (q4[ram6_ia]) ram6[ram6_a][ram6_ia * 2 +: 2] <= ram6_d[ram6_ia * 2 +: 2]; rd7 <= ram6[ram6_a]; end
  integer ram6_ib; always @(posedge clk) begin if (((q2[3] | en) | en)) for (ram6_ib = 0; ram6_ib < 3; ram6_ib = ram6_ib + 1) if (l5[ram6_ib]) ram6[ram6_b][ram6_ib * 2 +: 2] <= ram6_e[ram6_ib * 2 +: 2]; end
  reg f8; always @(negedge clk2) f8 <= en;
  reg [5:0] q9;
  always @(posedge clk2) if (q3[2]) q9 <= (l5 - l5); else q9 <= (q9 ^ 6'd5);
  assign o = {q2, q3, q4, l5, rd7, q9}; assign p = {en, sel, a1, f8};
endmodule
