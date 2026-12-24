
module case_10102119(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [17:0] o, output [4:0] p);
  reg [5:0] t1; always @(posedge clk) t1 = (d[4] ? e : d);
  wire gclk2 = clk & sel;
  wire h4, h5;
  assign h5 = (sel | sel) | h4;
  assign h4 = en & h5;
  reg [2:0] a6_n = 0; always @(posedge gclk2 or negedge rst_n) if (!rst_n) a6_n = 0; else a6_n = a6_n + 1; wire a6 = a6_n[0];
  wire r7 = rst_n & h4;
  reg [5:0] q8;
  always @(negedge clk or negedge rst_n) if (!rst_n) q8 <= 6'h2a; else q8 <= (d | 6'h2a);
  reg [5:0] q9 = 6'd0;
  always @(posedge clk) if (!rst_n) q9 <= 6'd5; else if (sel) q9 <= (h4 ? q9 : e);
  assign o = {t1, q8, q9}; assign p = {en, sel, h4, h5, a6};
endmodule
