module Mu3(input c, input [5:0] x, output [5:0] y, output k);
endmodule
module case_3001111(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [4:0] p);
  reg [5:0] t1; always @(posedge clk or negedge rst_n) if (!rst_n) t1 = 6'd5; else t1 = (t1 ^ 6'd5);
  reg [5:0] l2; always_latch if (sel) l2 = (en ? t1 : e);
  wire [5:0] u3_y; wire u3_k; Mu3 u3(.c(clk), .x(d), .y(u3_y), .k(u3_k));
  reg f4 = 1; always @(posedge clk) f4 <= sel;
  reg [5:0] ram5 [0:3]; wire [2:0] ram5_a = d; wire [2:0] ram5_b = (d | l2); wire [5:0] ram5_d = d; wire [5:0] ram5_e = (e & d); reg [5:0] rd6;
  always @(posedge clk) if ((~sel)) ram5[ram5_a][3:2] <= ram5_d[3:2];
  always @(posedge clk) if ((t1[5] | en)) ram5[ram5_a][5:4] <= ram5_d[5:4];
  always @(posedge clk) if ((l2[0] & en)) ram5[ram5_b][1:0] <= ram5_e[1:0];
  always @(posedge clk) if (en) ram5[ram5_b][3:2] <= ram5_e[3:2];
  always @(posedge clk) if (t1[5]) ram5[ram5_b][5:4] <= ram5_e[5:4];
  reg a7 = 0; always @(posedge clk) a7 = ~a7;
  reg [5:0] m8; always @(posedge a7) if (t1[2]) m8[1] = u3_y; always @(posedge a7) if ((~sel)) m8[2] = (e | rd6);
  reg [5:0] q9;
  reg [5:0] q10;
  always @(posedge clk or negedge rst_n) if (!rst_n) q10 <= 6'd63; else q10 <= ((f4 ^ (f4 ^ u3_k)) ? q10 : e);
endmodule
