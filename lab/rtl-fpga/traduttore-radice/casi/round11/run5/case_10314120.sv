
module case_10314120(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [17:0] o, output [6:0] p);
  wire h1, h2;
  assign h1 = e[0] & h2;
  assign h2 = en | h1;
  wire [3:0] k3;
  assign k3[3] = (~sel) ^ k3[2];
  assign k3[2] = e[0] | k3[1];
  assign k3[0] = h1 | e[2];
  assign k3[1] = h2 ^ k3[0];
  always @(posedge clk3) if (h1) $display("%d", d);
  always @(posedge clk2) if (e[4]) $display("%d", d);
  localparam q4_on = 1; reg [5:0] q4 = 6'd5;
  always @(posedge clk iff (q4_on && e[2])) q4 <= (e ^ e);
  always @(posedge clk2) if (e[2]) $display("%d", q4);
  reg a5 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a5 = 0; else if ((((~h2) | d[2]) | e[3])) a5 = ~a5;
  reg [5:0] q6 = 0; always @(posedge clk2) q6 <= $sampled(q4);
  reg [5:0] q7 = 6'd5;
  always @(posedge clk or negedge rst_n) if (!rst_n) q7 <= 6'd5; else if (q6[3]) q7 <= e;
  assign o = {q4, q6, q7}; assign p = {en, sel, h1, h2, k3[1], k3[3], a5};
endmodule
