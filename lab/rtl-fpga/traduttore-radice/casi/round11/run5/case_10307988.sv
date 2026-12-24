
module case_10307988(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [3:0] p);
  always @(posedge clk) if (e[4]) $display("%d", d);
  reg [5:0] q1 = 0; always @(posedge clk) q1 <= $past(d, 2);
  localparam q2_on = 0; reg [5:0] q2 = 6'd63;
  always @(posedge clk or negedge rst_n) if (!rst_n) q2 <= 0; else if (q2_on) q2 <= (q1 ^ d);
  wire [5:0] w3 = (e[3] ? q2 : d);
  reg [5:0] q4 = 0; always @(posedge clk) q4 <= $past((w3 + 6'd0), 2);
  reg [5:0] \q5-a ; always @(posedge clk) \q5-a  <= w3;
  wire h6, h7;
  assign h6 = sel & h7;
  assign h7 = w3[2] | h6;
  reg [5:0] q8;
  always @(posedge clk or negedge rst_n) if (!rst_n) q8 <= 6'd5; else if ((~h7)) q8 <= (w3 | e); else q8 <= (d + 6'h2a);
  assign o = {q1, q2, w3, q4, \q5-a , q8}; assign p = {en, sel, h6, h7};
endmodule
