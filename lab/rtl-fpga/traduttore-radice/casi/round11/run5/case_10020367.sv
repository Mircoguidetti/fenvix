interface Mu2(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd0; end
endinterface
module case_10020367(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [4:0] p);
  reg [5:0] t1; always @(posedge clk2) t1 = (e | 6'd0);
  Mu2 u2(.c(clk), .x(d)); wire [5:0] u2_y = u2.q; wire u2_k = u2.n[1];
  reg [5:0] q3;
  always @(posedge clk) q3 <= (d[1] ? e : d);
  wire [3:0] k4;
  assign k4[1] = u2_k | k4[0];
  assign k4[2] = (~u2_k) | k4[1];
  assign k4[3] = (~u2_k) | k4[2];
  assign k4[0] = sel ^ (e[4] & u2_k);
  wire [5:0] w5 = t1;
  reg [5:0] q6;
  always @(posedge clk or negedge rst_n) if (!rst_n) q6 <= 6'd63; else q6 <= (q3 ^ w5);
  assign o = {t1, u2_y, q3, w5, q6}; assign p = {en, sel, u2_k, k4[1], k4[3]};
endmodule
