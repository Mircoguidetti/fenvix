
module case_20301812(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [1:0] p);
  localparam [5:0] t1 [0:7] = '{6'd5, 6'd0, 6'd0, 6'd63, 6'd5, 6'd5, 6'd63, 6'd5};
  wire [5:0] q2 = t1[((((e - e)) / 6) % 7) & 7];
  always @(posedge clk) if (sel) $display("%d", d);
  reg [5:0] q3;
  always @(posedge clk or negedge rst_n) if (!rst_n) q3 <= 6'd5; else if (!rst_n) q3 <= 6'd5; else q3 <= (q2 + q2);
  reg [1:0] r4_s; always @(posedge clk or negedge rst_n) if (!rst_n) r4_s <= 0; else r4_s <= {r4_s[0], 1'b1}; wire r4 = r4_s[1];
  reg [5:0] ram5 [0:7]; wire [2:0] ram5_a = e; wire [2:0] ram5_b = (q2 & e); wire [5:0] ram5_d = (en ? q2 : e); wire [5:0] ram5_e = (q3 | 6'd63); reg [5:0] rd6;
  integer ram5_ia; always @(posedge clk) begin if ((~sel)) for (ram5_ia = 0; ram5_ia < 3; ram5_ia = ram5_ia + 1) if (q3[ram5_ia]) ram5[ram5_a][ram5_ia * 2 +: 2] <= ram5_d[ram5_ia * 2 +: 2]; rd6 <= ram5[ram5_a]; end
  integer ram5_ib; always @(posedge clk) begin if (sel) for (ram5_ib = 0; ram5_ib < 3; ram5_ib = ram5_ib + 1) if (d[ram5_ib]) ram5[ram5_b][ram5_ib * 2 +: 2] <= ram5_e[ram5_ib * 2 +: 2]; end
  wire [5:0] w7 = (sel ? q3 : d);
  reg [5:0] q8; always @(posedge clk) q8[q2[2:0] +: 3] <= (rd6 | 6'd0);
  reg hold10; always @* if (!clk) hold10 = w7[2]; wire gclk9 = clk & hold10;
  reg [5:0] q11;
  always @(posedge clk) if (en) q11 <= (q11 & 6'h2a); else q11 <= (q3 + e);
  assign o = {q2, q3, rd6, w7, q8, q11}; assign p = {en, sel};
endmodule
