//C clk=4@0
module case_21023737(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [2:0] p);
  wire rst = ~rst_n;
  reg g2_o = 0; always @(negedge clk) g2_o <= d[2]; wire g2 = clk | ~g2_o;
  wire [3:1] q1_k; assign q1_k[2] = q1_k[1] | en; assign q1_k[1] = (sel ^ en); assign q1_k[3] = q1_k[2] | (e < e);
  reg q1_s = 0; always @(negedge g2) q1_s = q1_k[3];
  reg [5:0] q1 = 0; always @(posedge q1_s) q1 <= q1 + 1;
  reg [5:0] q3 = 9; always @(posedge clk or negedge rst_n) if (!rst_n) q3 <= 55; else if ((q1 < q1)) q3 <= e;
  localparam [5:0] t4_T [0:3] = '{57, 14, 11, 7}; reg [1:0] t4_p = 3; always @(posedge clk) t4_p <= e[1:0];
  reg [5:0] t4_m [0:3]; integer t4_i; initial for (t4_i = 0; t4_i < 4; t4_i = t4_i + 1) t4_m[t4_i] = t4_T[3 - t4_i]; wire [5:0] t4 = t4_m[t4_p]; always @(negedge clk) if ((q1 < e)) t4_m[t4_p] <= e;
  function [5:0] f6(input [5:0] x); if (x[0]) f6 = x + 1; endfunction
  reg [5:0] q5; always @(negedge clk) q5 <= f6((en ? t4 : t4));
  function [5:0] f8(input [5:0] x); if (x[0]) f8 = x + 1; endfunction
  wire [5:0] q7 = f8((e - q1));
  reg [5:0] q9 = 9; always @(posedge clk or negedge rst_n) if (!rst_n) q9 <= 19; else q9 <= ((q7 < q5) ? q1 : q1);
  assign o = {q1, q3, t4, q5, q7, q9}; assign p = {en, sel, q1_s};
endmodule
