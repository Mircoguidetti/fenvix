
module case_10310733(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [59:0] o, output [3:0] p);
  reg [5:0] q1 = 5, q2 = 9; always @(posedge clk) if ((sel | sel)) {q1, q2} <= {q2, q1}; else {q1[2:0], q2} <= {q2[4:2], (d[1] ? d : e)};
  reg [5:0] q3 = 0; always @(posedge clk) q3 <= $past((sel ? d : q2), 2);
  wire b4 = sel;
  reg [5:0] q5 = 5, q6 = 9; always @(posedge clk2) if (d[1]) {q5, q6} = {q6, q5}; else {q5[2:0], q6} = {q6[4:2], (sel ? q3 : q1)};
  reg [5:0] q7 = 0; always @(posedge clk2) if (!rst_n) q7 <= 6'd5; else q7 <= $past((d - q1), 2);
  reg [5:0] q8;
  always @(posedge clk) if (!rst_n) q8 <= 6'h2a; else q8 <= (q7 & 6'd5);
  reg [5:0] q9;
  always @(negedge clk) if (q6[3]) q9 <= q6; else q9 <= (b4 ? q7 : q8);
  reg a10 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a10 = 0; else if (sel) a10 = ~a10;
  wire [5:0] w11 = q1;
  reg [5:0] q12;
  always @(posedge clk) q12 <= (q6 - q6);
  assign o = {q1, q2, q3, q5, q6, q7, q8, q9, w11, q12}; assign p = {en, sel, b4, a10};
endmodule
