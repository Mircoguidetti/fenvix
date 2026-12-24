
module case_10103642(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [17:0] o, output [6:0] p);
  reg f1 = 1; always @(posedge clk) f1 <= en;
  reg hold3; always @* if (!clk2) hold3 = d[5]; wire gclk2 = clk2 & hold3;
  reg [5:0] z4; always @(posedge clk) if (sel) z4 <= (e | 6'd0); else z4 = e;
  reg [2:0] a5_n = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) a5_n = 0; else a5_n = a5_n + 1; wire a5 = a5_n[0];
  reg [5:0] q6;
  always @(posedge clk) if (e[5]) q6 <= e; else q6 <= (d & 6'h2a);
  reg a7 = 0; always @(posedge gclk2) a7 = ~a7;
  wire b8 = (~a5);
  reg [5:0] l9; always_latch if (a7) l9 = (e ^ q6);
  reg f10; always @(posedge clk) f10 <= (b8 ^ (en & (en & sel)));
  reg [5:0] q11;
  always @(posedge clk) if (a5) q11 <= (q6 | d);
  assign o = {q6, l9, q11}; assign p = {en, sel, f1, a5, a7, b8, f10};
endmodule
