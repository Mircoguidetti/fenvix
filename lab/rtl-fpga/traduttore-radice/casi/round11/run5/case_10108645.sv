
module case_10108645(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [4:0] p);
  reg [5:0] z1; always @(posedge clk) if (en) z1 <= (e - 6'h2a); else z1 = (e + 6'd63);
  reg [5:0] q2 = 6'h2a;
  always @(posedge clk) q2 <= q2;
  wire h3, h4;
  assign h4 = en | h3;
  assign h3 = sel & h4;
  reg [5:0] q5;
  always @(posedge clk or negedge rst_n) if (!rst_n) q5 <= 6'd0; else if (e[3]) q5 <= (sel ? q2 : q2);
  reg [5:0] q6;
  always @(posedge clk) if (h3) q6 <= (q2 | e);
  reg div7; always @(posedge clk or negedge rst_n) if (!rst_n) div7 <= 0; else div7 <= ~div7;
  reg [5:0] q8 = 6'd5;
  always @(posedge clk) if (e[0]) q8 <= q2;
  assign o = {q2, q5, q6, q8}; assign p = {en, sel, h3, h4, div7};
endmodule
