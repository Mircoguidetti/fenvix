
module case_10307835(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [3:0] p);
  reg [5:0] t1; always @(posedge clk) t1 = (t1 & 6'd63);
  reg [5:0] z2; always @(posedge clk2) if (en) z2 <= (en ? t1 : t1); else z2 = t1;
  reg [5:0] q3;
  always @(posedge clk3 or negedge rst_n) if (!rst_n) q3 <= 6'd63; else q3 <= e;
  wire h4, h5;
  assign h4 = sel & h5;
  assign h5 = en | h4;
  reg [5:0] l6; always_latch if (clk3) l6 = (en ? d : t1);
  always @(posedge clk2) if (h5) $display("%d", e);
  reg [5:0] q7;
  always @(posedge clk3 or negedge rst_n) if (!rst_n) q7 <= 6'd63; else q7 <= d;
  reg [5:0] q8;
  always @(posedge clk) q8 <= q8;
  assign o = {t1, q3, l6, q7, q8}; assign p = {en, sel, h4, h5};
endmodule
