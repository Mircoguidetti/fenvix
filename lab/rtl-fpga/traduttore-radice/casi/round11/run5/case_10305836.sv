
module case_10305836(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [4:0] p);
  reg [5:0] t1 [0:7]; integer t1_i; always @(posedge clk or negedge rst_n) if (!rst_n) for (t1_i = 0; t1_i < 8; t1_i = t1_i + 1) t1[t1_i] <= t1_i * 9; else t1[(e / 9) & 7] <= e;
  reg [5:0] q2; always @(posedge clk) q2 <= t1[(d) / e];
  wire h3, h4;
  assign h4 = sel | h3;
  assign h3 = (sel ^ en) & h4;
  reg [5:0] \q5//x ; always @(posedge clk) \q5//x  <= (((~h3) ^ sel) ? e : d);
  reg a6 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a6 = 0; else if ((~sel)) a6 = ~a6;
  reg [5:0] q7 = 5, q8 = 9; always @(posedge clk2) if (h4) {q7, q8} <= {q8, q7}; else {q7[2:0], q8} <= {q8[4:2], (e & q2)};
  reg [5:0] q9;
  always @(posedge clk2) if (q8[4]) q9 <= (e[0] ? d : d);
  reg [5:0] q10;
  always @(posedge clk) if (!rst_n) q10 <= 6'd0; else if (en) q10 <= (h4 ? e : q9);
  assign o = {q2, \q5//x , q7, q8, q9, q10}; assign p = {en, sel, h3, h4, a6};
endmodule
