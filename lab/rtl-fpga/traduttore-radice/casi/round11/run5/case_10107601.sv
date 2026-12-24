
module case_10107601(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [17:0] o, output [5:0] p);
  reg [5:0] q1 = 6'd0;
  always @(negedge clk or negedge rst_n) if (!rst_n) q1 <= 6'd0; else if (!rst_n) q1 <= 6'd0; else if (sel) q1 <= (e & e); else q1 <= (e[2] ? q1 : e);
  wire h2, h3;
  assign h2 = (en ^ sel) & h3;
  assign h3 = (~sel) | h2;
  wire [3:0] k4;
  assign k4[1] = (en ^ (sel | h3)) | k4[0];
  assign k4[3] = h2 & k4[2];
  assign k4[0] = (~en) & (d[3] | (~sel));
  assign k4[2] = (~h3) & k4[1];
  reg hold6; always @* if (!clk2) hold6 = k4[1]; wire gclk5 = clk2 & hold6;
  reg [5:0] q7 = 6'd5;
  always @(negedge clk or negedge rst_n) if (!rst_n) q7 <= d; else q7 <= (d | 6'd5);
  reg [5:0] q8;
  always @(posedge clk or negedge rst_n) if (!rst_n) q8 <= 6'd0; else if (!rst_n) q8 <= 6'h2a; else if ((h3 & q7[1])) q8 <= (e & 6'h2a); else q8 <= (q1 & e);
  assign o = {q1, q7, q8}; assign p = {en, sel, h2, h3, k4[1], k4[3]};
endmodule
