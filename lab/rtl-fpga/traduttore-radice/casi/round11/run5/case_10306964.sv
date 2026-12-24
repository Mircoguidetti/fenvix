
module case_10306964(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [1:0] p);
  reg [5:0] q1;
  always @(negedge clk or negedge rst_n) if (!rst_n) q1 <= 6'd5; else q1 <= d;
  reg [5:0] q2 = 0; always @(posedge clk) q2 <= $sampled((en ? q1 : d));
  reg [5:0] q3;
  always @(posedge clk) if (!rst_n) q3 <= 6'd63; else q3 <= (q3 | q1);
  function [5:0] t4(input [5:0] x); case (x) 0: t4 = 6'h2a; 1: t4 = 6'd63; 2: t4 = 6'd63; 3: t4 = 6'd5; 4: t4 = 6'd5; 5: t4 = 6'd5; default: t4 = 0; endcase endfunction
  reg [5:0] q5; always @(posedge clk) q5 <= t4((((q3 - q2)) / 5) % 3);
  reg [5:0] t6; always @(posedge clk2) t6 = q1;
  reg [5:0] t7; always @(posedge clk) t7 = t6;
  reg [5:0] q8 = 6'd5;
  always @(posedge clk2) if (en) q8 <= (q8 - q1);
  assign o = {q1, q2, q3, q5, t6, t7, q8}; assign p = {en, sel};
endmodule
