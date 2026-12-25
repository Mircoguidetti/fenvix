module case_268301692_u0(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input int n, input byte by, input [7:0] fp, input [63:0] d, output reg [11:0] q0, output reg [0:0] q1, output reg [7:0] q2); // verilator no_inline_module

  typedef struct packed {logic [2:0] a; logic [4:0] b;} st; typedef enum logic [1:0] {A, B, C, D} en;
  reg [4:0] mi [0:9];
  function [4:0] fz(input [4:0] x); fz = x + 1; endfunction
  reg [11:0] x0;
  reg [6:5] x1;
  reg [0:7] x2;
  always @(posedge clk) begin
    mi[d[3:0] % 10] <= d[12:8];
    x0 = d; x0[i1u] = d[40]; x0[i1u + 1] = d[41]; x0[(((i5s % 3) - 4'sd6) && (-i1s))] = ~x0[(((i5s % 3) - 4'sd6) && (-i1s))];
    q0 <= x0;
    x1 <= d;
    q1 <= x1[((-(i5s & 7)) + 9) +: 1];
    x2 <= d;
    q2 <= x2[fz(5'((-i6s))) +: 8];
  end
endmodule

module case_268301692_u1_c0 #(parameter logic signed [7:0] P0 = 0, parameter shortreal P1 = 4, parameter P2 = 2) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic integer f(input integer a, input integer b); integer s, i; begin s = 3; if (a > b) s = a - b; else if (a == 3) s = 9; f = s; end endfunction
  localparam real L0 = 4'(('1 >>> 4));
  localparam byte L1 = ((0 ? P2 : int'(P1 * 3)) ? (int'(P1 * 3) ^ 8) : P2);
  localparam signed [9:0] L2 = |((int'(P1 * 3) ? P2 : P2));
  localparam W = (L1 & 7) + 1;
  wire [15:0] g;
  generate case (L1) 7: assign g = d + 2; 5'h1b: assign g = d ^ 5; default: assign g = d - 3; endcase endgenerate
  reg [((P0 > L1)) ? 5 : 2:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= {2{L1}} ^ d; z <= {L1, a}; end
  assign y = {d + L1} + g;
  assign v = {q, z};
endmodule
module case_268301692_u1_c1 #(parameter byte P0 = 5, parameter real P1 = -3.5, parameter shortreal P2 = 2.5) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic integer f(input integer a, input integer b); integer s, i; begin s = 3; unique if ((a & 1) == 1) s = 1; else if ((b & 1) == 1) s = 2; else s = 4; f = s; end endfunction
  localparam bit [5:0] L0 = ((1 + P0) ? (P0 ? int'(P2) : (P1 > 1.5)) : ((P1 > 1.5) - (P1 > 1.5)));
  localparam L1 = 9'(3'h4);
  localparam L2 = L1;
  localparam W = (L0 & 7) + 1;
  wire [15:0] g;
  assign g = {W{a}} + d;
  reg [($clog2(int'(P2))) ? 5 : 2:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= f(d, L0); z <= d + L0; end
  assign y = {$signed(d) < (P1 > 1.5)} + g;
  assign v = q + (z << 4);
endmodule
module case_268301692_u1(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output [40:0] y0_2, output [40:0] v0_2, output [40:0] y1_0, output [40:0] v1_0, output [40:0] y1_1, output [40:0] v1_1, output reg [4:0] r0, output reg [8:0] r1, output reg [4:0] r2, output reg [7:0] r3);
  case_268301692_u1_c0 #(.P0(2'sh0), .P2('1)) u0_0(clk, a, d, y0_0, v0_0);
  case_268301692_u1_c0 u0_1(clk, a, e, y0_1, v0_1); defparam u0_1.P0 = 2; defparam u0_1.P1 = 4; defparam u0_1.P2 = 1'sh0;
  case_268301692_u1_c0 #(.P0(16'h4c65), .P1(2.5)) u0_2(clk, a, e, y0_2, v0_2);
  case_268301692_u1_c1 u1_0(clk, a, d, y1_0, v1_0);
  case_268301692_u1_c1 #(.P0(6), .P1(2.5), .P2(3.49)) u1_1(clk, a, e, y1_1, v1_1);
  always @(posedge clk) begin
    r0 <= (d * 8'd1) / ~(~e);
    r1 <= ({d[7:4], d[3:0]} / (e | 8'h0)) + e;
    r2 <= ((d / 8'd1) / {d[7:4], d[3:0]}) + e;
    r3 <= d[7:0] / (d / 8'd1);
  end
endmodule

module case_268301692_u2(input clk, input [0:0] a1, input [2:0] a3, input [4:0] a5, input [7:0] a8, input [32:0] a33, input signed [0:0] s1, input signed [2:0] s3, input signed [4:0] s5, input signed [7:0] s8, input signed [32:0] s33, output reg signed [7:0] q0, output reg signed [31:0] q1, output reg [0:0] q2, output reg [3:0] q3, output reg [1:0] q4, output reg signed [32:0] q5);
  localparam [64:0] P0 = 8'hb0;
  localparam [7:0] P1 = signed'((16'sh2571 ? P0 : unsigned'(32'hc188515c)));
  localparam signed [15:0] P2 = (P1 <= (P1 == shortint'(192)));
  always @(posedge clk) begin
    q0 <= (('1 + (P2 <= P2)) || ((P1 == {4'(P2), 4'(P2)}) || ((P0 <= '1) <<< '0)));
    q1 <= (s5 !== signed'('1)) + s8;
    q2 <= ((8'sh58 > (P1 - ^(4'd0))) ~^ P2) - a3;
    case (a8) 2'h0: q3 <= a3; 8'shf5: q3 <= P2; default: q3 <= 2'sh3; endcase
    q4 <= 44;
    q5 <= a33 ~^ 8'shc6;
  end
endmodule

module case_268301692(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [998:0] o);
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk | ~open2;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [11:0] w0_q0;
  wire [0:0] w0_q1;
  wire [7:0] w0_q2;
  case_268301692_u0 u0(.clk(gate), .i1u(bus0[16:16]), .i1s(bus0[9:9]), .i2u(bus0[14:13]), .i2s(bus0[9:8]), .i3u(bus0[11:9]), .i3s(bus0[14:12] ^ {d, e}), .i4u(bus0[15:12]), .i4s(bus0[17:14]), .i5u(bus0[9:5] ^ {d, e}), .i5s(bus0[14:10]), .i6u(bus0[23:18] ^ {d, e}), .i6s(bus0[20:15]), .i7u(bus0[13:7] ^ {d, e}), .i7s(bus0[11:5]), .n(bus0[23:0]), .by(bus0[8:1]), .fp(bus0[21:14] ^ {d, e}), .d(bus0[23:0]), .q0(w0_q0), .q1(w0_q1), .q2(w0_q2));
  wire some0 = w0_q0[0];
  wire [44:0] bus1 = {w0_q0, w0_q1, w0_q2, bus0};
  wire [40:0] w1_y0_0;
  wire [40:0] w1_v0_0;
  wire [40:0] w1_y0_1;
  wire [40:0] w1_v0_1;
  wire [40:0] w1_y0_2;
  wire [40:0] w1_v0_2;
  wire [40:0] w1_y1_0;
  wire [40:0] w1_v1_0;
  wire [40:0] w1_y1_1;
  wire [40:0] w1_v1_1;
  wire [4:0] w1_r0;
  wire [8:0] w1_r1;
  wire [4:0] w1_r2;
  wire [7:0] w1_r3;
  case_268301692_u1 u1(.clk(clk), .a(bus1[12:12]), .d(bus1[32:25] ^ {d, e}), .e(bus1[29:22] ^ {d, e}), .y0_0(w1_y0_0), .v0_0(w1_v0_0), .y0_1(w1_y0_1), .v0_1(w1_v0_1), .y0_2(w1_y0_2), .v0_2(w1_v0_2), .y1_0(w1_y1_0), .v1_0(w1_v1_0), .y1_1(w1_y1_1), .v1_1(w1_v1_1), .r0(w1_r0), .r1(w1_r1), .r2(w1_r2), .r3(w1_r3));
  wire some1 = w1_y0_0[0];
  wire [481:0] bus2 = {w1_y0_0, w1_v0_0, w1_y0_1, w1_v0_1, w1_y0_2, w1_v0_2, w1_y1_0, w1_v1_0, w1_y1_1, w1_v1_1, w1_r0, w1_r1, w1_r2, w1_r3, bus1};
  wire [7:0] w2_q0;
  wire [31:0] w2_q1;
  wire [0:0] w2_q2;
  wire [3:0] w2_q3;
  wire [1:0] w2_q4;
  wire [32:0] w2_q5;
  case_268301692_u2 u2(.clk(~clk), .a1(bus2[69:69]), .a3(bus2[49:47]), .a5(bus2[337:333]), .a8(bus2[446:439]), .a33(bus2[214:182]), .s1(bus2[104:104]), .s3(bus2[271:269]), .s5(bus2[156:152]), .s8(bus2[79:72] ^ {d, e}), .s33(bus2[257:225]), .q0(w2_q0), .q1(w2_q1), .q2(w2_q2), .q3(w2_q3), .q4(w2_q4), .q5(w2_q5));
  wire some2 = w2_q0[0];
  wire [561:0] bus3 = {w2_q0, w2_q1, w2_q2, w2_q3, w2_q4, w2_q5, bus2};
  wire [40:0] w3_y0_0;
  wire [40:0] w3_v0_0;
  wire [40:0] w3_y0_1;
  wire [40:0] w3_v0_1;
  wire [40:0] w3_y0_2;
  wire [40:0] w3_v0_2;
  wire [40:0] w3_y1_0;
  wire [40:0] w3_v1_0;
  wire [40:0] w3_y1_1;
  wire [40:0] w3_v1_1;
  wire [4:0] w3_r0;
  wire [8:0] w3_r1;
  wire [4:0] w3_r2;
  wire [7:0] w3_r3;
  case_268301692_u1 u3(.clk(gate2), .a(bus3[220:220]), .d(bus3[279:272]), .e(bus3[453:446]), .y0_0(w3_y0_0), .v0_0(w3_v0_0), .y0_1(w3_y0_1), .v0_1(w3_v0_1), .y0_2(w3_y0_2), .v0_2(w3_v0_2), .y1_0(w3_y1_0), .v1_0(w3_v1_0), .y1_1(w3_y1_1), .v1_1(w3_v1_1), .r0(w3_r0), .r1(w3_r1), .r2(w3_r2), .r3(w3_r3));
  assign o = {w3_y0_0, w3_v0_0, w3_y0_1, w3_v0_1, w3_y0_2, w3_v0_2, w3_y1_0, w3_v1_0, w3_y1_1, w3_v1_1, w3_r0, w3_r1, w3_r2, w3_r3, bus3};
endmodule
