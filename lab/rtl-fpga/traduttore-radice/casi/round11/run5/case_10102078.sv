
module case_10102078(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [5:0] p);
  reg [5:0] q1;
  always @(posedge clk or negedge rst_n) if (!rst_n) q1 <= 6'd0; else if (!rst_n) q1 <= 6'd5; else q1 <= (d + 6'd5);
  wire h2, h3;
  assign h2 = en & h3;
  assign h3 = sel | h2;
  reg [5:0] q4 = 6'd63;
  always @(posedge clk2) q4 <= (q1 & d);
  reg [5:0] q5;
  always @(posedge clk or negedge rst_n) if (!rst_n) q5 <= d; else if ((h3 & (~h2))) q5 <= (e - 6'd63);
  wire h6, h7;
  assign h6 = en & h7;
  assign h7 = sel | h6;
  wire gclk8 = clk & h7;
  reg [5:0] q10;
  always @(posedge clk) if (!rst_n) q10 <= 6'h2a; else q10 <= (e | q4);
  assign o = {q1, q4, q5, q10}; assign p = {en, sel, h2, h3, h6, h7};
endmodule
