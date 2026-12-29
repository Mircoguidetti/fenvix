
module case_2000300002(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [17:0] o, output [5:0] p);
  reg [5:0] t1; always @(posedge clk) t1 = (d + 6'd0);
  reg f2; always @(negedge clk) f2 <= en;
  reg [5:0] q3;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q3 <= 6'd63; else if (d[4]) q3 <= e;
  wire h4, h5;
  assign h5 = sel | h4;
  assign h4 = (~en) & h5;
  reg div6; always @(posedge clk or negedge rst_n) if (!rst_n) div6 <= 0; else div6 <= ~div6;
  reg [5:0] q7;
  always @(posedge clk or negedge rst_n) if (!rst_n) q7 <= 6'h2a; else q7 <= (q3 ^ 6'd0);
  assign o = {t1, q3, q7}; assign p = {en, sel, f2, h4, h5, div6};
endmodule
