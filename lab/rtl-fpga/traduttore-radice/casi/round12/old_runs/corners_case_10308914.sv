module Mu4(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd5; end assign y = q; assign k = n[1];
endmodule
module case_10308914(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [6:0] p);
  reg [5:0] q1 = 0; always @(posedge clk2) if ($rose(e[2])) q1 <= q1 + 1;
  reg [5:0] ram2 [0:7]; wire [2:0] ram2_a = (en ? q1 : q1); wire [2:0] ram2_b = (e | e); wire [5:0] ram2_d = (d + 6'h2a); wire [5:0] ram2_e = d; reg [5:0] rd3;
  integer ram2_ia; always @(posedge clk2) begin if (en) for (ram2_ia = 0; ram2_ia < 3; ram2_ia = ram2_ia + 1) if (d[ram2_ia]) ram2[ram2_a][ram2_ia * 2 +: 2] <= ram2_d[ram2_ia * 2 +: 2]; rd3 <= ram2[ram2_a]; end
  integer ram2_ib; always @(posedge clk) begin if (en) for (ram2_ib = 0; ram2_ib < 3; ram2_ib = ram2_ib + 1) if (q1[ram2_ib]) ram2[ram2_b][ram2_ib * 2 +: 2] <= ram2_e[ram2_ib * 2 +: 2]; end
  wire [5:0] u4_y; wire u4_k; Mu4 u4(.c(clk2), .x(d), .y(u4_y), .k(u4_k));
  wire b5 = (u4_y[3] ^ u4_y[5]);
  reg [5:0] q6;
  always @(posedge clk) if (q1[3]) q6 <= (q6 - e);
  wire h7, h8;
  assign h7 = sel & h8;
  assign h8 = e[1] | h7;
  reg f9 = 1; always @(posedge clk or negedge rst_n) if (!rst_n) f9 <= 0; else f9 <= h7;
  localparam q10_on = 0; reg [5:0] q10 = 6'd0;
  always @(posedge clk iff (q10_on && (e[1] & (en ^ (~en))))) q10 <= e;
  reg [5:0] q11;
  always @(posedge clk2) if (h7) q11 <= (q10[3] ? q11 : q10);
  reg [5:0] q12 = 6'd5;
  always @(posedge clk2) if ((f9 ^ (h7 & e[0]))) q12 <= (d ^ 6'd63);
  assign o = {q1, rd3, u4_y, q6, q10, q11, q12}; assign p = {en, sel, u4_k, b5, h7, h8, f9};
endmodule
