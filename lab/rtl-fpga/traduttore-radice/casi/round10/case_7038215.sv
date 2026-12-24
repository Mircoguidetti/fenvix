module Mu5(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'h2a; end assign y = q; assign k = n[1];
endmodule
module Mu6(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'h2a; end assign y = q; assign k = n[1];
endmodule
module case_7038215_u0(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [3:0] p, output logic [5:0] o_v2 [0:3]);
  wire r1 = rst_n & sel;
  reg [5:0] v2 [0:3], v2_d [0:3]; always_comb begin v2_d = v2; if (sel) v2_d[e[1:0]] = v2_d[e[1:0]] + 1; if (en) v2_d[e[1:0]] = (e - 6'd5); end
  always_ff @(posedge clk2 or negedge r1) if (!r1) v2 <= '{default: 0}; else v2 <= v2_d; assign o_v2 = v2;
  wire [5:0] w3 = (d | d);
  reg [5:0] q4 = 6'd63;
  always @(posedge clk2) if (!rst_n) q4 <= 6'd5; else q4 <= (v2[2] - d);
  wire [5:0] u5_y; wire u5_k; Mu5 u5(.c(clk2), .x(e), .y(u5_y), .k(u5_k));
  wire [5:0] u6_y; wire u6_k; Mu6 u6(.c(clk), .x(e), .y(u6_y), .k(u6_k));
  reg [5:0] q7;
  always @(posedge clk or negedge r1) if (!r1) q7 <= 6'd0; else q7 <= (q7 | 6'd63);
  assign o = {v2[2], w3, q4, u5_y, u6_y, q7}; assign p = {en, sel, u5_k, u6_k};
endmodule

module case_7038215_u1(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input int n, input byte by, input [7:0] fp, input [63:0] d, output reg [0:9] q0, output reg [2:0] q1, output reg [2:0] q2); // verilator no_inline_module

  typedef struct packed {logic [2:0] a; logic [4:0] b;} st; typedef enum logic [1:0] {A, B, C, D} en;
  reg [4:0] mi [0:9];
  function [4:0] fz(input [4:0] x); fz = x + 1; endfunction
  reg [7:5] x1;
  reg [1:3] x2;
  always @(posedge clk) begin
    mi[d[3:0] % 10] <= d[12:8];
    if (d[11]) q0[(n >> i4s) +: 3] <= d[2:0];
    x1 = d; x1[(18 - i3u)] = d[40]; x1[(18 - i3u) + 1] = d[41]; x1[(fp[(!i2u)] + (i7s | i6s))] = ~x1[(fp[(!i2u)] + (i7s | i6s))];
    q1 <= x1;
    x2 <= d;
    q2 <= x2[(~6'((i5u % 8))) -: 3];
  end
endmodule


module case_7038215_u2(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [3:0] p);
  wire h1, h2;
  assign h1 = (d[3] ^ (((~en) ^ sel) ^ e[2])) & h2;
  assign h2 = sel | h1;
  reg [5:0] m3; always @(posedge clk) if (d[4]) m3[1] <= (e & d); always @(posedge clk) if (en) m3[2] <= (e ^ 6'd0);
  wire [5:0] w4 = (h2 ? e : m3);
  reg [1:0] r5_s; always @(posedge clk or negedge rst_n) if (!rst_n) r5_s <= 0; else r5_s <= {r5_s[0], 1'b1}; wire r5 = r5_s[1];
  reg [5:0] q6;
  always_ff @(posedge clk iff w4[4]) if ((~en)) q6 <= (w4 - 6'h2a);
  reg [1:0] r7_s; always @(posedge clk or negedge r5) if (!r5) r7_s <= 0; else r7_s <= {r7_s[0], 1'b1}; wire r7 = r7_s[1];
  integer i8; reg [5:0] q9, q10; always @(posedge clk) for (i8 = 0; i8 < 6; i8 = i8 + 1) q9[i8] <= q6[5 - i8]; always @(posedge clk) for (i8 = 0; i8 < 3; i8 = i8 + 1) q10[2 * i8] <= q9[i8];
  reg [5:0] q11;
  always @(posedge clk) if (d[2]) q11 <= (q9 - w4);
  assign o = {m3, w4, q6, q9, q10, q11}; assign p = {en, sel, h1, h2};
endmodule

module case_7038215_u3(input clk, input [0:0] a1, input [2:0] a3, input [4:0] a5, input [7:0] a8, input [32:0] a33, input signed [0:0] s1, input signed [2:0] s3, input signed [4:0] s5, input signed [7:0] s8, input signed [32:0] s33, output reg [39:0] q0, output reg [31:0] q1, output reg [0:0] q2, output reg [5:0] q3, output reg [39:0] q4, output reg signed [3:0] q5);
  localparam [10:0] P0 = '1;
  localparam signed [15:0] P1 = ^(((6'h12 && 1'sh1) ? (2'd0 >> 191) : 3'h5));
  localparam [15:0] P2 = (shortint'(8'h81) * P0);
  always @(posedge clk) begin
    q0 <= (~|((5'sh0 <<< 4)) === P1) ^ a5;
    if ((1'h0 - (((P1 <<< '1) ~^ &(P2)) % {3{8'(P0)}}))) q1 <= s3; else q1 <= (int'((18 | P2)) >> 6'shc);
    q2 <= (s1 | (65 >= (8'hb8 || ((P0 !== 1'sd0) / P2)))) == a5;
    q3 <= s5 & (P0 ? P2 : |(&(16'sh4d6d)));
    case (s33) $unsigned((P1 > P1)): q4 <= a33; (3'd0 >>> 33'sh320a9d0c): q4 <= $unsigned({3{8'(16'sh73a)}}); default: q4 <= '1; endcase
    q5 <= ((P2 << 33'h164128e0b) <<< 2);
  end
endmodule

module case_7038215(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [242:0] o);
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk & open2;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [35:0] w0_o;
  wire [3:0] w0_p;
  case_7038215_u0 u0(.clk(clk2), .clk2(clk), .rst_n(bus0[23]), .en(bus0[20:20]), .sel(bus0[23:23]), .d(bus0[20:15] ^ {d, e}), .e(bus0[11:6]), .o(w0_o), .p(w0_p), .o_v2());
  wire some0 = w0_o[0];
  wire [63:0] bus1 = {w0_o, w0_p, bus0};
  wire [9:0] w1_q0;
  wire [2:0] w1_q1;
  wire [2:0] w1_q2;
  case_7038215_u1 u1(.clk(gate2), .i1u(bus1[7:7] ^ {d, e}), .i1s(bus1[14:14]), .i2u(bus1[1:0] ^ {d, e}), .i2s(bus1[45:44]), .i3u(bus1[41:39] ^ {d, e}), .i3s(bus1[37:35] ^ {d, e}), .i4u(bus1[40:37]), .i4s(bus1[42:39]), .i5u(bus1[23:19]), .i5s(bus1[35:31] ^ {d, e}), .i6u(bus1[38:33]), .i6s(bus1[29:24]), .i7u(bus1[52:46]), .i7s(bus1[39:33] ^ {d, e}), .n(bus1[36:5]), .by(bus1[43:36] ^ {d, e}), .fp(bus1[35:28]), .d(bus1[63:0]), .q0(w1_q0), .q1(w1_q1), .q2(w1_q2));
  wire [79:0] bus2 = {w1_q0, w1_q1, w1_q2, bus1};
  wire [35:0] w2_o;
  wire [3:0] w2_p;
  case_7038215_u2 u2(.clk(some0), .clk2(clk2), .rst_n(rst_n), .en(bus2[50:50] ^ {d, e}), .sel(bus2[62:62] ^ {d, e}), .d(bus2[32:27] ^ {d, e}), .e(bus2[37:32]), .o(w2_o), .p(w2_p));
  wire [119:0] bus3 = {w2_o, w2_p, bus2};
  wire [39:0] w3_q0;
  wire [31:0] w3_q1;
  wire [0:0] w3_q2;
  wire [5:0] w3_q3;
  wire [39:0] w3_q4;
  wire [3:0] w3_q5;
  case_7038215_u3 u3(.clk(clk), .a1(bus3[29:29] ^ {d, e}), .a3(bus3[25:23]), .a5(bus3[30:26] ^ {d, e}), .a8(bus3[95:88]), .a33(bus3[94:62]), .s1(bus3[34:34]), .s3(bus3[48:46] ^ {d, e}), .s5(bus3[113:109] ^ {d, e}), .s8(bus3[40:33]), .s33(bus3[97:65]), .q0(w3_q0), .q1(w3_q1), .q2(w3_q2), .q3(w3_q3), .q4(w3_q4), .q5(w3_q5));
  assign o = {w3_q0, w3_q1, w3_q2, w3_q3, w3_q4, w3_q5, bus3};
endmodule
