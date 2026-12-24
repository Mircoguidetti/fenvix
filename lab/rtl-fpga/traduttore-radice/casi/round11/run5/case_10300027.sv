
module case_10300027(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [47:0] o, output [3:0] p);
  reg [5:0] z1; always @(posedge clk2) if ((((~sel) ^ e[0]) & (e[0] | d[1]))) z1 <= (e - 6'd5); else z1 = (e - 6'd5);
  reg [5:0] q2 = 5, q3 = 9; always @(posedge clk2) if (sel) {q2, q3} = {q3, q2}; else {q2[2:0], q3} = {q3[4:2], (sel ? d : d)};
  wire [5:0] t4 [0:7]; assign t4[0] = q3; assign t4[1] = q2; assign t4[2] = q3; assign t4[3] = z1; assign t4[4] = q3; assign t4[5] = e; assign t4[6] = d; assign t4[7] = z1;
  wire [5:0] q5 = t4[(((q2 | 6'd63)) / 8) & 7];
  localparam q6_on = 1; reg [5:0] q6 = 6'd5;
  always @(posedge clk) if (q6_on) q6 <= (q5 | 6'd63);
  reg f7 = 1; always @(posedge clk) f7 <= sel;
  reg [5:0] q8;
  always @(posedge clk) if (!rst_n) q8 <= 6'd0; else if (en) q8 <= e; else q8 <= ((~f7) ? z1 : q2);
  reg [5:0] q9 = 0; always @(posedge clk) q9 <= $sampled((q3 - d));
  reg f10 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) f10 <= 0; else f10 <= en;
  reg [5:0] q11;
  always @(posedge clk or negedge rst_n) if (!rst_n) q11 <= 6'd63; else if (q6[0]) q11 <= (d - 6'd63);
  assign o = {z1, q2, q3, q5, q6, q8, q9, q11}; assign p = {en, sel, f7, f10};
endmodule
