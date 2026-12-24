//C clk=2@0
module case_21008043(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [2:0] p);
  wire rst = ~rst_n;
  wire g2 = ~clk;
  wire [3:1] q1_k; assign q1_k[2] = q1_k[1] | ~sel; assign q1_k[1] = ~en; assign q1_k[3] = q1_k[2] | ~sel;
  reg q1_s = 0; always @(negedge g2) q1_s = q1_k[3];
  reg [5:0] q1 = 0; always @(posedge q1_s) q1 <= (e + 1);
  reg [5:0] q3_m, q3; always_latch if (~clk) q3_m = (e + 1); always_latch if (clk) q3 = q3_m;
  function [5:0] f5(input [5:0] x); if (x[0]) f5 = x + 1; endfunction
  wire [5:0] q4 = f5((e[3] ? q1 : q3));
  function [5:0] f7(input [5:0] x); if (x[0]) f7 = x + 1; endfunction
  reg [5:0] q6; always @(posedge clk) q6 <= f7((e ^ q4));
  assign o = {q1, q3, q4, q6}; assign p = {en, sel, q1_s};
endmodule
