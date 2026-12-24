interface Mu2(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'd0; end
endinterface
module case_10301020(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [4:0] p, output logic [5:0] o_v5 [0:3]);
  reg [2:0] a1_n = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) a1_n = 0; else a1_n = a1_n + 1; wire a1 = a1_n[2];
  Mu2 u2(.c(clk), .x(d)); wire [5:0] u2_y = u2.q; wire u2_k = u2.n[1];
  reg [5:0] q3 = 5, q4 = 9; always @(posedge clk) if (a1) {q3, q4} <= {q4, q3}; else {q3[2:0], q4} <= {q4[4:2], (e | 6'h2a)};
  reg [5:0] v5 [0:3], v5_d [0:3]; always_comb begin v5_d = v5; if (en) v5_d[u2_y[1:0]] = v5_d[u2_y[1:0]] + 1; if (d[2]) v5_d[u2_y[1:0]] = (u2_y | d); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) v5 <= '{default: 0}; else v5 <= v5_d; assign o_v5 = v5;
  reg [5:0] q6 = 0; always @(posedge clk) if ($rose(u2_y[2])) q6 <= q6 + 1;
  reg f7; always @(posedge clk) f7 <= sel;
  reg [5:0] q8 = 6'd0;
  always @(negedge clk or negedge rst_n) if (!rst_n) q8 <= 6'd0; else if (sel) q8 <= (q3 ^ 6'd5); else q8 <= (q8 | 6'd0);
  reg [5:0] q9 = 6'h2a;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q9 <= 6'd0; else if (q3[4]) q9 <= (q6 - 6'd63); else q9 <= (sel ? e : d);
  assign o = {u2_y, q3, q4, v5[1], q6, q8, q9}; assign p = {en, sel, a1, u2_k, f7};
endmodule
