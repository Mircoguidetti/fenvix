interface Mu4(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'd5; end
endinterface
interface Mu5(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd5; end
endinterface
module case_10100453(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [6:0] p);
  wire b1 = en;
  wire b2 = (sel ^ (b1 | e[5]));
  reg [5:0] q3;
  always @(negedge clk2 or negedge rst_n) if (!rst_n) q3 <= 6'd5; else q3 <= (q3 ^ 6'd63);
  Mu4 u4(.c(clk), .x(e)); wire [5:0] u4_y = u4.q; wire u4_k = u4.n[1];
  Mu5 u5(.c(clk), .x(q3)); wire [5:0] u5_y = u5.q; wire u5_k = u5.n[1];
  reg [2:0] a6_n = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) a6_n = 0; else a6_n = a6_n + 1; wire a6 = a6_n[0];
  reg [5:0] t7; always @(posedge clk) t7 = (u4_y & q3);
  reg [5:0] q8 = 6'h2a;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q8 <= 6'h2a; else if (b1) q8 <= (q3[4] ? d : e); else q8 <= t7;
  assign o = {q3, u4_y, u5_y, t7, q8}; assign p = {en, sel, b1, b2, u4_k, u5_k, a6};
endmodule
