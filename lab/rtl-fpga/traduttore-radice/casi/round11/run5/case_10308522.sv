
module case_10308522(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [3:0] p);
  reg div1; always @(posedge clk or negedge rst_n) if (!rst_n) div1 <= 0; else div1 <= ~div1;
  reg [5:0] q2 = 0; always @(posedge clk) q2 <= $sampled((en ? d : d));
  localparam q3_on = 0; reg [5:0] q3 = 6'd0;
  reg [5:0] q3_m [0:3]; always @(posedge clk) if (q3_on && e[2]) q3_m[q2[1:0]] <= (q2 - 6'h2a); always @* q3 = q3_m[e[1:0]];
  reg [5:0] t4; always @(posedge clk2) t4 = d;
  reg [2:0] a5_n = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a5_n = 0; else a5_n = a5_n + 1; wire a5 = a5_n[0];
  reg [5:0] q6 = 0; always @(posedge clk2) if (!a5) q6 <= 6'd0; else q6 <= $past((a5 ? t4 : q3));
  reg [5:0] q7;
  always @(negedge clk or negedge rst_n) if (!rst_n) q7 <= 6'h2a; else if (div1) q7 <= q7;
  assign o = {q2, q3, t4, q6, q7}; assign p = {en, sel, div1, a5};
endmodule
