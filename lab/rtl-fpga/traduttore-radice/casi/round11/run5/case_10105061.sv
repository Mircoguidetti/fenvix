
module case_10105061(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [5:0] o, output [6:0] p);
  wire h1, h2;
  assign h2 = sel | h1;
  assign h1 = ((d[5] & en) | en) & h2;
  wire r3 = rst_n & (h1 | sel);
  wire s4 = clk2 | en;
  reg div5; always @(posedge clk2 or negedge rst_n) if (!rst_n) div5 <= 0; else div5 <= ~div5;
  reg hold7; always @* if (!div5) hold7 = (e[1] | en); wire gclk6 = div5 & hold7;
  wire s8 = gclk6 | sel;
  reg [5:0] q9;
  always @(posedge clk) q9 <= (e + 6'd63);
  assign o = {q9}; assign p = {en, sel, h1, h2, s4, div5, s8};
endmodule
