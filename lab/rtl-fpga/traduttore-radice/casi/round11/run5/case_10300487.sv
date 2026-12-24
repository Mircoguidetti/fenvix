
module case_10300487(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [4:0] p);
  reg div1 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) div1 <= 0; else div1 <= ~div1;
  reg [5:0] q2;
  always @(posedge clk) if (d[2]) q2 <= (e | 6'h2a); else q2 <= (d - 6'd0);
  reg [5:0] q3 = 0; always @(posedge clk) if ($fell(sel) | $stable(d)) q3 <= d;
  reg [5:0] q4 = 6'd63;
  always @(posedge div1 or negedge rst_n) if (!rst_n) q4 <= 6'd5; else q4 <= (q4 & q3);
  wire h5, h6;
  assign h6 = en | h5;
  assign h5 = e[3] & h6;
  reg [5:0] q7;
  always @(posedge clk or negedge rst_n) if (!rst_n) q7 <= 6'd63; else if (h5) q7 <= (q2[2] ? q2 : d); else q7 <= (e & d);
  assign o = {q2, q3, q4, q7}; assign p = {en, sel, div1, h5, h6};
endmodule
