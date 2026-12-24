
module case_10109630(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [3:0] p);
  wire gclk1 = clk & en;
  reg [5:0] q3;
  always @(posedge clk or negedge rst_n) if (!rst_n) q3 <= 6'd63; else if (!rst_n) q3 <= 6'd5; else q3 <= (d ^ 6'd5);
  reg f4 = 1; always @(posedge clk or negedge rst_n) if (!rst_n) f4 <= 1; else f4 <= q3[4];
  reg [5:0] q5 = 6'd0;
  always @(posedge clk or negedge rst_n) if (!rst_n) q5 <= 6'd5; else if (q3[5]) q5 <= (q5 - 6'd0);
  reg hold7; always @* if (!clk) hold7 = f4; wire gclk6 = clk & hold7;
  reg [2:0] a8_n = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a8_n = 0; else a8_n = a8_n + 1; wire a8 = a8_n[1];
  reg [5:0] ram9 [0:3]; wire [2:0] ram9_a = (e ^ 6'd0); wire [2:0] ram9_b = ((~en) ? e : q3); wire [5:0] ram9_d = (q5 | 6'd63); wire [5:0] ram9_e = (d - 6'd0); reg [5:0] rd10;
  integer ram9_ia; always @(posedge clk2) begin if (q3[2]) for (ram9_ia = 0; ram9_ia < 3; ram9_ia = ram9_ia + 1) if (q5[ram9_ia]) ram9[ram9_a][ram9_ia * 2 +: 2] <= ram9_d[ram9_ia * 2 +: 2]; rd10 <= ram9[ram9_a]; end
  integer ram9_ib; always @(posedge clk) begin if (e[4]) for (ram9_ib = 0; ram9_ib < 3; ram9_ib = ram9_ib + 1) if (q5[ram9_ib]) ram9[ram9_b][ram9_ib * 2 +: 2] <= ram9_e[ram9_ib * 2 +: 2]; end
  reg [5:0] q11;
  always @(negedge clk2) if (a8) q11 <= d;
  reg [5:0] q12;
  always @(posedge clk) if (en) q12 <= (sel ? q12 : e);
  assign o = {q3, q5, rd10, q11, q12}; assign p = {en, sel, f4, a8};
endmodule
