
module case_10313074(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [5:0] p);
  reg f1; always @(posedge clk) f1 <= (e[2] & sel);
  reg [5:0] q2 = 6'd0;
  always @(posedge clk or negedge rst_n) if (!rst_n) q2 <= 6'd63; else q2 <= (e & 6'd0);
  reg [5:0] q3 = 0; always @(posedge clk) if ($changed(d)) q3 <= (f1 ? q2 : q2);
  reg [5:0] q4;
  always @(posedge clk) if (!rst_n) q4 <= 6'd0; else q4 <= ((~en) ? q4 : e);
  wire h5, h6;
  assign h5 = e[5] & h6;
  assign h6 = sel | h5;
  wire s7 = clk & f1;
  reg [5:0] q8;
  always @(posedge clk) if (!rst_n) q8 <= 6'd0; else if (h6) q8 <= (q8 & q3); else q8 <= (q3 + 6'd63);
  assign o = {q2, q3, q4, q8}; assign p = {en, sel, f1, h5, h6, s7};
endmodule
