interface Mu4(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'd0; end
endinterface
module case_10027270(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [6:0] p, output logic [5:0] o_v5 [0:3]);
  reg f1 = 1; always @(posedge clk or negedge rst_n) if (!rst_n) f1 <= 0; else f1 <= sel;
  wire h2, h3;
  assign h3 = (sel & d[5]) | h2;
  assign h2 = d[4] & h3;
  Mu4 u4(.c(clk), .x(d)); wire [5:0] u4_y = u4.q; wire u4_k = u4.n[1];
  reg [5:0] v5 [0:3], v5_d [0:3]; always_comb begin v5_d = v5; if (e[0]) v5_d[u4_y[1:0]] = v5_d[u4_y[1:0]] + 1; if (((~en) & (en | h3))) v5_d[u4_y[1:0]] = e; end
  always_ff @(posedge clk or negedge f1) if (!f1) v5 <= '{default: 0}; else v5 <= v5_d; assign o_v5 = v5;
  reg [5:0] q6;
  always @(posedge clk or negedge f1) if (!f1) q6 <= 6'd5; else if (u4_y[4]) q6 <= u4_y; else q6 <= (q6 - e);
  reg f7; always @(posedge clk or negedge rst_n) if (!rst_n) f7 <= 0; else f7 <= h2;
  reg [5:0] q8;
  always_ff @(posedge clk iff u4_y[3]) q8 <= d;
  reg [5:0] q9 = 6'h2a;
  always @(negedge clk) if ((en | (f1 ^ (~h3)))) q9 <= q6;
  assign o = {u4_y, v5[0], q6, q8, q9}; assign p = {en, sel, f1, h2, h3, u4_k, f7};
endmodule
