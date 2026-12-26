//N
// round11/run5/case_10305766.sv case_10305766

module case_1627005007(input ck_m, input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [3:0] p);
  reg [2:0] a1_n = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) a1_n = 0; else a1_n = a1_n + 1; wire a1 = a1_n[2];
  reg [5:0] q2 = 0; always @(posedge clk) if ($changed((d - 6'h2a))) q2 <= (d[5] ? e : e);
  reg [5:0] t3; always @(posedge clk2) t3 = (e[5] ? q2 : d);
  reg [5:0] q4 = 0; always @(posedge ck_m) q4 <= $sampled(q2);
  wire s5 = a1 & a1;
  reg [5:0] q6 = 0; always @(posedge clk) if ($rose(q4[3])) q6 <= q6 + 1;
  reg [5:0] t7; always @(posedge clk) t7 = (a1 ? t3 : d);
  reg [5:0] q8 = 6'h2a;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q8 <= 6'd5; else q8 <= (e[1] ? q8 : t7);
  assign o = {q2, t3, q4, q6, t7, q8}; assign p = {en, sel, a1, s5};
endmodule

