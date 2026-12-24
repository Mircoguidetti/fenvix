module Mu6(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'h2a; end assign y = q; assign k = n[1];
endmodule
module case_8003987_u0(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [5:0] p);
  reg [5:0] m1; always @(posedge clk) if (sel) m1 <= e; always @(posedge clk) if (en) m1 <= d;
  reg [5:0] q2;
  always @(negedge clk) if ((sel & (~sel))) q2 <= (e[2] ? e : m1); else q2 <= ((~sel) ? q2 : m1);
  wire [3:0] k3;
  assign k3[0] = en ^ sel;
  assign k3[3] = d[4] ^ k3[2];
  assign k3[1] = q2[1] ^ k3[0];
  assign k3[2] = (~sel) | k3[1];
  reg [5:0] ram4 [0:3]; wire [2:0] ram4_a = d; wire [2:0] ram4_b = (q2 + 6'd0); wire [5:0] ram4_d = (d ^ q2); wire [5:0] ram4_e = (e & 6'h2a); reg [5:0] rd5;
  integer ram4_ia; always @(posedge clk) begin if (k3[1]) for (ram4_ia = 0; ram4_ia < 3; ram4_ia = ram4_ia + 1) if (m1[ram4_ia]) ram4[ram4_a][ram4_ia * 2 +: 2] <= ram4_d[ram4_ia * 2 +: 2]; rd5 <= ram4[ram4_a]; end
  integer ram4_ib; always @(posedge clk) begin if (k3[1]) for (ram4_ib = 0; ram4_ib < 3; ram4_ib = ram4_ib + 1) if (m1[ram4_ib]) ram4[ram4_b][ram4_ib * 2 +: 2] <= ram4_e[ram4_ib * 2 +: 2]; end
  wire [5:0] u6_y; wire u6_k; Mu6 u6(.c(clk), .x(q2), .y(u6_y), .k(u6_k));
  reg a7 = 0; always @(posedge u6_k) a7 = ~a7;
  integer i8; reg [5:0] q9, q10; always @(posedge clk) for (i8 = 0; i8 < 6; i8 = i8 + 1) q9[i8] <= e[5 - i8]; always @(posedge clk) for (i8 = 0; i8 < 3; i8 = i8 + 1) q10[2 * i8] <= q9[i8];
  reg [5:0] q11;
  always @(posedge u6_k) q11 <= (q11 + 6'd5);
  assign o = {m1, q2, rd5, u6_y, q9, q10, q11}; assign p = {en, sel, k3[1], k3[3], u6_k, a7};
endmodule


module case_8003987_u1(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [2:0] p);
  reg [5:0] q1;
  always @(posedge clk or negedge rst_n) if (!rst_n) q1 <= e; else if (sel) q1 <= q1;
  reg [5:0] q2 = 6'h2a;
  always @(posedge clk) if ((~en)) q2 <= (d ^ 6'd63);
  reg [5:0] q3 = 6'd63;
  always @(posedge clk2) if (sel) q3 <= (q2 ^ q2);
  reg [5:0] q4 = 6'd5;
  always @(posedge clk or negedge rst_n) if (!rst_n) q4 <= 6'd63; else q4 <= q3;
  reg a5 = 0; reg [5:0] q6; always @(posedge clk2) begin a5 = en; q6 <= (d + q4); end
  reg [5:0] t7; always @(posedge a5) t7 = (q2 - 6'd0);
  reg [5:0] q8;
  always @(posedge a5 or negedge rst_n) if (!rst_n) q8 <= 6'd63; else q8 <= q8;
  assign o = {q1, q2, q3, q4, q6, t7, q8}; assign p = {en, sel, a5};
endmodule

module case_8003987_u2(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [7:0] p); // verilator no_inline_module

  reg f1; always @(posedge clk2 or negedge rst_n) if (!rst_n) f1 <= 0; else f1 <= en;
  reg f2 = 0; always @(negedge clk or negedge rst_n) if (!rst_n) f2 <= 1; else f2 <= d[2];
  reg [5:0] q3;
  always_ff @(posedge clk iff f2) if (((~f2) ^ ((~en) | d[3]))) q3 <= q3;
  reg div4; always @(posedge clk2 or negedge rst_n) if (!rst_n) div4 <= 0; else div4 <= ~div4;
  reg f5 = 0; always @(posedge div4 or negedge rst_n) if (!rst_n) f5 <= 1; else f5 <= div4;
  reg [5:0] q6;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q6 <= 6'd0; else q6 <= (d & q3);
  reg [5:0] q7;
  always @(posedge clk) q7 <= (q3 - e);
  wire gclk8 = clk & en;
  reg div10 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) div10 <= 0; else div10 <= ~div10;
  reg f11 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) f11 <= 1; else f11 <= (~sel);
  reg [5:0] q12;
  always @(posedge clk or negedge rst_n) if (!rst_n) q12 <= 6'd63; else if (!rst_n) q12 <= 6'h2a; else q12 <= (q12 | 6'd63);
  assign o = {q3, q6, q7, q12}; assign p = {en, sel, f1, f2, div4, f5, div10, f11};
endmodule

module case_8003987(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [148:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk | ~open2;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [41:0] w0_o;
  wire [5:0] w0_p;
  case_8003987_u0 u0(.clk(clk), .clk2(clk2), .rst_n(bus0[3]), .en(bus0[5:5] ^ {d, e}), .sel(bus0[8:8]), .d(bus0[20:15] ^ {d, e}), .e(bus0[20:15]), .o(w0_o), .p(w0_p));
  wire [71:0] bus1 = {w0_o, w0_p, bus0};
  wire [41:0] w1_o;
  wire [2:0] w1_p;
  case_8003987_u1 u1(.clk(half), .clk2(gate2), .rst_n(bus1[65]), .en(bus1[26:26] ^ {d, e}), .sel(bus1[23:23]), .d(bus1[71:66]), .e(bus1[46:41] ^ {d, e}), .o(w1_o), .p(w1_p));
  wire some1 = w1_o[0];
  wire [116:0] bus2 = {w1_o, w1_p, bus1};
  wire [23:0] w2_o;
  wire [7:0] w2_p;
  case_8003987_u2 u2(.clk(clk2), .clk2(clk), .rst_n(late[1]), .en(bus2[65:65]), .sel(bus2[64:64] ^ {d, e}), .d(bus2[57:52]), .e(bus2[80:75] ^ {d, e}), .o(w2_o), .p(w2_p));
  assign o = {w2_o, w2_p, bus2};
endmodule
