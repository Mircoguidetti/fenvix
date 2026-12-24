
module case_6011560(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [11:0] o, output [9:0] p);
  reg a1 = 0; always @(posedge clk) a1 = ~a1;
  reg [2:0] a2_n = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a2_n = 0; else a2_n = a2_n + 1; wire a2 = a2_n[0];
  reg [5:0] t3; always @(posedge clk or negedge rst_n) if (!rst_n) t3 = 6'h2a; else t3 = (sel ? e : e);
  reg f4 = 1; always @(posedge clk or negedge rst_n) if (!rst_n) f4 <= 0; else f4 <= e[0];
  reg a5 = 0; always @(posedge clk) a5 = ~a5;
  reg f6; always @(posedge a5 or negedge rst_n) if (!rst_n) f6 <= 1; else f6 <= a5;
  reg [2:0] a7_n = 0; always @(posedge a1 or negedge rst_n) if (!rst_n) a7_n = 0; else a7_n = a7_n + 1; wire a7 = a7_n[0];
  wire h8, h9;
  assign h9 = a5 | h8;
  assign h8 = (~sel) & h9;
  reg [5:0] q10 = 6'd0;
  always_ff @(posedge a5 iff (h8 & h9)) if (f4) q10 <= e; else q10 <= (f4 ? q10 : d);
  assign o = {t3, q10}; assign p = {en, sel, a1, a2, f4, a5, f6, a7, h8, h9};
endmodule
