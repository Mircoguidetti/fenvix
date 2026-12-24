
module case_6005332(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [11:0] o, output [6:0] p);
  reg [5:0] q1 = 6'h2a;
  always @(posedge clk or negedge rst_n) if (!rst_n) q1 <= 6'h2a; else if (!rst_n) q1 <= 6'd5; else if (en) q1 <= (q1 - 6'd63);
  wire h2, h3;
  assign h3 = e[0] | h2;
  assign h2 = q1[4] & h3;
  reg div4 = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) div4 <= 0; else div4 <= ~div4;
  reg [2:0] a5_n = 0; always @(posedge div4 or negedge rst_n) if (!rst_n) a5_n = 0; else a5_n = a5_n + 1; wire a5 = a5_n[2];
  reg f6 = 0; always @(posedge a5 or negedge rst_n) if (!rst_n) f6 <= 1; else f6 <= a5;
  reg [5:0] q7;
  always @(negedge div4) if (q1[4]) q7 <= (d - e); else q7 <= q7;
  assign o = {q1, q7}; assign p = {en, sel, h2, h3, div4, a5, f6};
endmodule
