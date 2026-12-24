
module case_7119606(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [17:0] o, output [6:0] p);
  reg [5:0] t1; always @(posedge clk) t1 = e;
  reg a2 = 0; always @(posedge clk) a2 = ~a2;
  wire [3:0] k3;
  assign k3[0] = t1[3] ^ a2;
  assign k3[1] = d[1] | k3[0];
  assign k3[3] = d[5] | k3[2];
  assign k3[2] = a2 & k3[1];
  reg [5:0] t4; always @(posedge clk) t4 = (t4 - 6'd0);
  wire h5, h6;
  assign h6 = e[2] | h5;
  assign h5 = sel & h6;
  reg hold8; always @* if (!a2) hold8 = sel; wire gclk7 = a2 & hold8;
  reg [5:0] q9;
  always_ff @(posedge gclk7 iff (k3[1] ^ h5)) if (en) q9 <= (q9 - 6'd63); else q9 <= (q9 | t4);
  assign o = {t1, t4, q9}; assign p = {en, sel, a2, k3[1], k3[3], h5, h6};
endmodule
