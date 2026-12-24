
module case_10312894(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [5:0] p);
  localparam [5:0] t1 [0:7] = '{6'd63, 6'd0, 6'd63, 6'd0, 6'd0, 6'd5, 6'd5, 6'd63};
  reg [5:0] q2; always @(posedge clk) q2 <= t1[((d) / 11) & 7];
  wire b3 = sel;
  wire h4, h5;
  assign h4 = en & h5;
  assign h5 = b3 | h4;
  reg [5:0] \q6.b ; always @(posedge clk) \q6.b  <= d;
  reg div7; always @(posedge clk or negedge rst_n) if (!rst_n) div7 <= 0; else div7 <= ~div7;
  reg [5:0] q8 = 0; always @(posedge clk) if ($fell(div7) | $stable((h5 ? q2 : d))) q8 <= (h5 ? q2 : d);
  localparam q9_on = 0; reg [5:0] q9 = 6'd0;
  always @(posedge clk iff (q9_on && b3)) q9 <= (q2 & q2);
  reg [5:0] q10 = 6'h2a;
  always @(posedge div7 or negedge rst_n) if (!rst_n) q10 <= 6'h2a; else q10 <= (en ? q2 : d);
  assign o = {q2, \q6.b , q8, q9, q10}; assign p = {en, sel, b3, h4, h5, div7};
endmodule
