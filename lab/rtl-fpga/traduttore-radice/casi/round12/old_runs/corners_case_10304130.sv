
module case_10304130(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [7:0] p);
  localparam q1_on = 1; reg [5:0] q1 = 6'd5;
  reg [5:0] q1_m [0:3]; always @(posedge clk) if (q1_on && (~en)) q1_m[e[1:0]] <= (e[1] ? d : d); always @* q1 = q1_m[d[1:0]];
  reg [5:0] q2 = 0; always @(posedge clk) if ($fell(sel) | $stable(d)) q2 <= d;
  wire h3, h4;
  assign h4 = e[2] | h3;
  assign h3 = en & h4;
  wire [5:0] t5 [0:7]; assign t5[0] = e; assign t5[1] = q2; assign t5[2] = q2; assign t5[3] = q2; assign t5[4] = e; assign t5[5] = d; assign t5[6] = e; assign t5[7] = d;
  reg [5:0] q6; always @(posedge clk) q6 <= t5[(((((~h3) ? q1 : e)) / 5) % 7) & 7];
  wire h7, h8;
  assign h8 = en | h7;
  assign h7 = q6[5] & h8;
  wire s9 = clk | en;
  reg [5:0] q10 = 0; always @(posedge clk) q10 <= $past(e, 2);
  reg f11 = 1; always @(posedge clk) f11 <= (h8 | q6[5]);
  reg [5:0] q12;
  always @(negedge clk or negedge rst_n) if (!rst_n) q12 <= 6'd63; else q12 <= (q12 - 6'd63);
  assign o = {q1, q2, q6, q10, q12}; assign p = {en, sel, h3, h4, h7, h8, s9, f11};
endmodule
