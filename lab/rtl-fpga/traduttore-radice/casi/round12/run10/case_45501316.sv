module case_45501316_u0(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [2:0] p);
  wire [5:0] w1 = (d + 6'd0);
  reg div2 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) div2 <= 0; else div2 <= ~div2;
  wire r3 = rst_n & en;
  reg [5:0] l4; always @* if (div2 & sel) l4 = (w1 | d);
  reg [5:0] q5 = 6'h2a;
  always @(posedge clk) if (!r3) q5 <= 6'd63; else if ((div2 | l4[1])) q5 <= (l4 ^ 6'd5); else q5 <= e;
  reg [5:0] mem6 [0:15]; wire [3:0] mem6_a = l4; wire [3:0] mem6_b = (q5 + 6'd0);
  always @(posedge clk) if (d[3]) mem6[mem6_a] <= (q5 + l4);
  always @(posedge clk2) if ((~en)) mem6[mem6_b] <= (e & w1);
  reg [5:0] rd7; always @(posedge div2) rd7 <= mem6[mem6_b];
  wire mclk8 = en ? clk2 : ~clk;
  reg hold10; always_latch if (clk) hold10 = (~sel); wire gclk9 = clk | hold10;
  reg [5:0] mem11 [0:4]; wire [3:0] mem11_a = (l4 | 6'h2a); wire [3:0] mem11_b = (rd7 ^ l4);
  always @(posedge gclk9) if (en) mem11[mem11_a] <= (sel ? rd7 : rd7);
  reg [5:0] rd12; always @(posedge div2) rd12 <= mem11[mem11_b];
  reg [1:0] r13_s; always @(posedge clk2 or negedge r3) if (!r3) r13_s <= 0; else r13_s <= {r13_s[0], 1'b1}; wire r13 = r13_s[1];
  reg [5:0] q14;
  always @(posedge clk2 or negedge rst_n) if (!rst_n) q14 <= 6'd63; else q14 <= (en ? d : l4);
  assign o = {w1, l4, q5, rd7, rd12, q14}; assign p = {en, sel, div2};
endmodule

module case_45501316_u1(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input int n, input byte by, input [7:0] fp, input [63:0] d, output reg [7:3] q0, output reg [15:0] q1, output reg [2:0] q2);
  typedef struct packed {logic [2:0] a; logic [4:0] b;} st; typedef enum logic [1:0] {A, B, C, D} en;
  reg [4:0] mi [0:9];
  function [4:0] fz(input [4:0] x); fz = x + 1; endfunction
  reg [15:0] x1;
  reg [1:12] x2;
  always @(posedge clk) begin
    mi[d[3:0] % 10] <= d[12:8];
    if (d[4]) q0[((i5u % 4) >> 3) -: 5] <= d[4:0];
    x1 = d; x1[by] = d[40]; x1[by + 1] = d[41]; x1[i5u] = ~x1[i5u];
    q1 <= x1;
    x2 <= d;
    q2 <= x2[(i6s && ((i7u + 7) - 8)) +: 3];
  end
endmodule

module case_45501316_u2_c0 #(parameter integer P0 = '1, parameter [1:0] P1 = 5'sh5) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function integer f(input integer a, input integer b); integer s, i; begin s = a; for (i = 0; i < 4; i = i + 1) if (a[i]) s = i; f = s; end endfunction
  localparam shortreal L0 = $clog2((P0 ** 2));
  localparam W = (P1 & 7) + 1;
  wire [15:0] g;
  generate if (P1 == P1) assign g = d + 1; else assign g = ~d; endgenerate
  reg [W-1:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= (P1 ? 33'sh18dedef52 : P0); z <= d + P1; end
  assign y = {$signed(d) < P1} + g;
  assign v = q + (z << 4);
endmodule
module case_45501316_u2_c1 #(parameter signed [0:0] P0 = 2'sh2) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic int f(input int a, input int b); int s, i; begin s = 0; i = a; while (i > 1) begin i = i >> 1; s = s + 1; end f = s; end endfunction
  localparam bit [0:0] L0 = 4'bx1;
  localparam [9:0] L1 = P0;
  localparam shortreal L2 = L0;
  localparam W = (L1 & 7) + 1;
  wire [15:0] g;
  generate if (L1 > 5'sh18) assign g = d + 1; else assign g = ~d; endgenerate
  reg [((int'(L2 * 3) / int'(L2 * 3))) ? 5 : 2:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= d[L1 & 7]; z <= {2{L1}} ^ d; end
  assign y = {L1 ? d : 3} + g;
  assign v = {q, z};
endmodule
module case_45501316_u2(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output [40:0] y1_0, output [40:0] v1_0, output [40:0] y1_1, output [40:0] v1_1, output [40:0] y1_2, output [40:0] v1_2, output reg [7:0] r0, output reg [12:0] r1, output reg [4:0] r2, output reg [4:0] r3);
  case_45501316_u2_c0 u0_0(clk, a, d, y0_0, v0_0);
  case_45501316_u2_c0 #(.P1(2'h1)) u0_1(clk, a, d ^ e, y0_1, v0_1);
  case_45501316_u2_c1 u1_0(clk, a, e, y1_0, v1_0);
  case_45501316_u2_c1 u1_1(clk, a, e, y1_1, v1_1);
  case_45501316_u2_c1 u1_2(clk, a, e, y1_2, v1_2);
  always @(posedge clk) begin
    r0 <= d[7:0] / {d[7:4], d[3:0]};
    r1 <= $signed((e / 8'd1)) / $signed((e | 8'h0));
    r2 <= $signed((d / 8'd1)) / $signed({d[7:4], d[3:0]});
    r3 <= (d / 8'd1) / (e | 8'h0);
  end
endmodule

module case_45501316(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [527:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [35:0] w0_o;
  wire [2:0] w0_p;
  case_45501316_u0 u0(.clk(half), .clk2(clk2), .rst_n(late[1]), .en(bus0[9:9]), .sel(bus0[0:0]), .d(bus0[7:2] ^ {d, e}), .e(bus0[14:9]), .o(w0_o), .p(w0_p));
  wire [62:0] bus1 = {w0_o, w0_p, bus0};
  wire [4:0] w1_q0;
  wire [15:0] w1_q1;
  wire [2:0] w1_q2;
  case_45501316_u1 u1(.clk(gate), .i1u(bus1[18:18]), .i1s(bus1[58:58] ^ {d, e}), .i2u(bus1[3:2]), .i2s(bus1[3:2]), .i3u(bus1[60:58] ^ {d, e}), .i3s(bus1[32:30] ^ {d, e}), .i4u(bus1[7:4] ^ {d, e}), .i4s(bus1[45:42]), .i5u(bus1[45:41]), .i5s(bus1[5:1] ^ {d, e}), .i6u(bus1[32:27]), .i6s(bus1[6:1] ^ {d, e}), .i7u(bus1[50:44] ^ {d, e}), .i7s(bus1[18:12] ^ {d, e}), .n(bus1[39:8]), .by(bus1[26:19]), .fp(bus1[39:32] ^ {d, e}), .d(bus1[62:0]), .q0(w1_q0), .q1(w1_q1), .q2(w1_q2));
  wire some1 = w1_q0[0];
  wire [86:0] bus2 = {w1_q0, w1_q1, w1_q2, bus1};
  wire [40:0] w2_y0_0;
  wire [40:0] w2_v0_0;
  wire [40:0] w2_y0_1;
  wire [40:0] w2_v0_1;
  wire [40:0] w2_y1_0;
  wire [40:0] w2_v1_0;
  wire [40:0] w2_y1_1;
  wire [40:0] w2_v1_1;
  wire [40:0] w2_y1_2;
  wire [40:0] w2_v1_2;
  wire [7:0] w2_r0;
  wire [12:0] w2_r1;
  wire [4:0] w2_r2;
  wire [4:0] w2_r3;
  case_45501316_u2 u2(.clk(clk), .a(bus2[16:16] ^ {d, e}), .d(bus2[49:42]), .e(bus2[23:16]), .y0_0(w2_y0_0), .v0_0(w2_v0_0), .y0_1(w2_y0_1), .v0_1(w2_v0_1), .y1_0(w2_y1_0), .v1_0(w2_v1_0), .y1_1(w2_y1_1), .v1_1(w2_v1_1), .y1_2(w2_y1_2), .v1_2(w2_v1_2), .r0(w2_r0), .r1(w2_r1), .r2(w2_r2), .r3(w2_r3));
  assign o = {w2_y0_0, w2_v0_0, w2_y0_1, w2_v0_1, w2_y1_0, w2_v1_0, w2_y1_1, w2_v1_1, w2_y1_2, w2_v1_2, w2_r0, w2_r1, w2_r2, w2_r3, bus2};
endmodule
