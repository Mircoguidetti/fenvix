
module case_10108650(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [17:0] o, output [4:0] p);
  reg a1 = 0; always @(posedge clk) a1 = ~a1;
  reg [5:0] z2; always @(posedge clk) if (a1) z2 <= (e | e); else z2 = e;
  reg f3 = 0; always @(posedge clk) f3 <= en;
  reg f4 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) f4 <= 0; else f4 <= (~sel);
  integer i5; reg [5:0] q6, q7; always @(posedge clk) for (i5 = 0; i5 < 6; i5 = i5 + 1) q6[i5] <= d[5 - i5]; always @(posedge clk) for (i5 = 0; i5 < 3; i5 = i5 + 1) q7[2 * i5] <= q6[i5];
  reg [5:0] q8;
  always @(posedge clk) if (!rst_n) q8 <= 6'd0; else q8 <= (q8 & 6'd63);
  assign o = {q6, q7, q8}; assign p = {en, sel, a1, f3, f4};
endmodule
