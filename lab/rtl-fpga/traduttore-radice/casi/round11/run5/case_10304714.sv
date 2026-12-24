
module case_10304714(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [5:0] p);
  reg [5:0] q1 = 6'd5;
  always @(posedge clk) q1 <= (en ? q1 : e);
  wire [3:0] k2;
  assign k2[1] = (((~sel) ^ e[2]) | en) & k2[0];
  assign k2[3] = (q1[0] ^ e[1]) ^ k2[2];
  assign k2[0] = sel & sel;
  assign k2[2] = d[1] & k2[1];
  reg [5:0] q3 = 5, q4 = 9; always @(posedge clk) if (sel) {q3, q4} = {q4, q3}; else {q3[2:0], q4} = {q4[4:2], (d - d)};
  localparam [5:0] t5 [0:7] = '{6'd0, 6'h2a, 6'd5, 6'h2a, 6'd63, 6'd0, 6'd63, 6'd5};
  wire [5:0] q6 = t5[((q4) / 10) & 7];
  wire [3:0] k7;
  assign k7[2] = sel & k7[1];
  assign k7[0] = (~k2[3]) & en;
  assign k7[1] = ((~k2[3]) | q4[1]) & k7[0];
  assign k7[3] = en ^ k7[2];
  reg [5:0] q8 = 6'd63;
  always @(posedge clk3 or negedge rst_n) if (!rst_n) q8 <= 6'h2a; else if (q3[3]) q8 <= (q3 + 6'h2a); else q8 <= (q6 & 6'd0);
  assign o = {q1, q3, q4, q6, q8}; assign p = {en, sel, k2[1], k2[3], k7[1], k7[3]};
endmodule
