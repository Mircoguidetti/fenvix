module t(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [8:0] p);
  reg [5:0] m1; always @(posedge clk2) if (en) m1[1] <= d; always @(posedge clk) if (en) m1[5:2] <= (e & 6'd0);
  reg div2 = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) div2 <= 0; else div2 <= ~div2;
  reg [5:0] tm [0:15]; always @(posedge clk) tm[0] = (e - m1); wire [5:0] t3 = tm[d[5:2] & 4'd0 | {3'd0, sel & !sel}];
  reg [2:0] a4_n = 0; always @(posedge clk2 or negedge rst_n) if (!rst_n) a4_n = 0; else a4_n = a4_n + 1; wire a4 = a4_n[2];
  reg a5 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a5 = 0; else if ((~div2)) a5 = ~a5;
  reg f6 = 1; always @(posedge clk2 or negedge rst_n) if (!rst_n) f6 <= 1; else f6 <= d[0];
  reg [5:0] l7; always @* if (sel & (div2 & t3[3])) l7 = t3;
  wire [3:0] k8;
  assign k8[3] = d[5] | k8[2];
  assign k8[2] = f6 | k8[1];
  assign k8[1] = l7[0] ^ k8[0];
  assign k8[0] = t3[0] & e[5];
  reg a9 = 0; always @(posedge clk2) a9 = ~a9;
  reg [5:0] q10;
  always_ff @(posedge a4 iff div2) q10 <= (q10 | m1);
  assign o = {m1, t3, l7, q10}; assign p = {en, sel, div2, a4, a5, f6, k8[1], k8[3], a9};
endmodule
