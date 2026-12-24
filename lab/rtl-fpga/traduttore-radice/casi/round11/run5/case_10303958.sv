
module case_10303958(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [3:0] p);
  reg [5:0] q1;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q1 <= 6'd0; else q1 <= q1;
  wire [5:0] t2 [0:7]; assign t2[0] = e; assign t2[1] = d; assign t2[2] = e; assign t2[3] = e; assign t2[4] = q1; assign t2[5] = d; assign t2[6] = e; assign t2[7] = q1;
  reg [5:0] q3; always @(posedge clk2) q3 <= t2[((e) / 10) & 7];
  localparam q4_on = 0; reg [5:0] q4 = 6'h2a;
  always @(posedge clk) if (q4_on) q4 <= q1;
  wire s5 = clk ^ sel;
  reg [5:0] m6; always @(posedge clk) if (en) m6[3:0] <= (d ^ q4); always @(posedge clk3) if (s5) m6 <= q4;
  localparam q7_on = 0; reg [5:0] q7 = 6'h2a;
  always @(posedge clk3 iff (q7_on && q4[1])) q7 <= (q4 ^ 6'h2a);
  reg [5:0] q8 = 6'd0;
  always @(negedge clk) if ((q3[3] & d[3])) q8 <= (q8 | d);
  wire b9 = (m6[0] | d[0]);
  reg [5:0] q10;
  always @(posedge clk or negedge rst_n) if (!rst_n) q10 <= m6; else if (q1[3]) q10 <= (q10 + 6'd5);
  assign o = {q1, q3, q4, m6, q7, q8, q10}; assign p = {en, sel, s5, b9};
endmodule
