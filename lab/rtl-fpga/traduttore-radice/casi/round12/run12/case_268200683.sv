module case_268200683_u0_c0 #(parameter bit [7:0] P0 = 8'shff) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function integer f(input integer a, input integer b); integer s, i; begin s = 3; for (i = 0; i < (b & 7); i = i + 1) s = s + (a >> i); f = s; end endfunction
  localparam L0 = ((8 || 8) < P0);
  localparam int L1 = P0;
  localparam real L2 = P0;
  localparam W = (L1 & 7) + 1;
  wire [15:0] g;
  assign g = {W{a}} + d;
  reg [((5'sh16 * L1)) & 7:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= d + L1; z <= ($rtoi(L2) % P0); end
  assign y = {$signed(d) < $rtoi(L2)} + g;
  assign v = {q, z};
endmodule
module case_268200683_u0_c1 #(parameter real P0 = 3.49) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function integer f(input integer a, input integer b); f = a + b; endfunction
  localparam shortint L0 = (((P0 > 1.5) + (P0 > 1.5)) > $bits((P0 > 1.5)));
  localparam L1 = (5 < (L0 / 3));
  localparam L2 = $clog2((L0 == (P0 > 1.5)));
  localparam W = ((P0 > 1.5) & 7) + 1;
  wire [15:0] g;
  generate if ((P0 > 1.5) == L0) assign g = d + 1; else assign g = ~d; endgenerate
  reg [W-1:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= ((P0 > 1.5) - L1); z <= d[(P0 > 1.5) & 7]; end
  assign y = {(P0 > 1.5) ? d : 3} + g;
  assign v = q + (z << 4);
endmodule
module case_268200683_u0(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output [40:0] y0_2, output [40:0] v0_2, output [40:0] y1_0, output [40:0] v1_0, output [40:0] y1_1, output [40:0] v1_1, output reg [8:0] r0, output reg [4:0] r1, output reg [8:0] r2, output reg [8:0] r3);
  case_268200683_u0_c0 u0_0(clk, a, d, y0_0, v0_0);
  case_268200683_u0_c0 #(.P0(16'hec53)) u0_1(clk, a, e, y0_1, v0_1);
  case_268200683_u0_c0 u0_2(clk, a, e, y0_2, v0_2);
  case_268200683_u0_c1 u1_0(clk, a, d, y1_0, v1_0);
  case_268200683_u0_c1 u1_1(clk, a, d, y1_1, v1_1); defparam u1_1.P0 = 16777217.0;
  always @(posedge clk) begin
    r0 <= ~(~d) / (8'hff & e);
    r1 <= ~(~d) / (d * 8'd1);
    r2 <= $signed((d << 0)) / $signed((e << 0));
    r3 <= ((d / 8'd1) / (8'hff & e)) + e;
  end
endmodule

module case_268200683_u1(input clk, input [0:0] a1, input [2:0] a3, input [4:0] a5, input [7:0] a8, input [32:0] a33, input signed [0:0] s1, input signed [2:0] s3, input signed [4:0] s5, input signed [7:0] s8, input signed [32:0] s33, output reg signed [10:0] q0, output reg [31:0] q1, output reg [4:0] q2, output reg [2:0] q3, output reg signed [39:0] q4, output reg [5:0] q5); // verilator no_inline_module

  localparam signed [0:0] P0 = (3'sh1 ? 42 : unsigned'(33'sd0));
  localparam P1 = ((5'sh0 >>> 6) >> 0);
  localparam signed [31:0] P2 = byte'(32'heb2c3f3c);
  always @(posedge clk) begin
    q0 <= a3 ? (~&(((5'h12 ? '0 : 2'h3) === +(P1))) ^ 6'sh34) : P2;
    case (s5) byte'(8'h66): q1 <= s3; $signed(P1): q1 <= 3'h6; default: q1 <= 6'ha; endcase
    q2 <= ~&(P1);
    q3 <= s1 >= ((((4'h1 % 3'sd0) / (P0 / 2'h1)) <<< 77) >> 2);
    q4 <= ^((((16'sh13c9 == '0) !== 8'sh8c) && (shortint'(5'h0) != 32'sd0)));
    q5 <= s5 & (P2 <<< '1);
  end
endmodule

module case_268200683_u2(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [8:0] i9u, input signed [8:0] i9s, input [11:0] i12u, input signed [11:0] i12s, input [15:0] i16u, input signed [15:0] i16s, input [30:0] i31u, input signed [30:0] i31s, input [31:0] i32u, input signed [31:0] i32s, input [32:0] i33u, input signed [32:0] i33s, output reg [47:0] q0, output reg [6:0] q1, output reg [0:0] q2, output reg signed [31:0] q3, output reg [7:0] q4, output reg [1:0] q5);
  typedef struct packed {logic signed [2:0] a; logic [4:0] b;} st;
  localparam signed [3:0] PS = -3; localparam [4:0] PU = 21; localparam PI = -7;
  st s; assign s = i9u; reg signed [5:0] m [0:3];
  function automatic signed [6:0] fs(input signed [4:0] x, input [3:0] y); fs = x - y; endfunction
  function automatic [8:0] fu(input [6:0] x, input signed [7:0] y); fu = x + y; endfunction
  function automatic signed [15:0] fm(input signed [2:0] x, input signed [9:0] y); fm = x * y; endfunction
  reg [19:0] v4;
  always @(posedge clk) begin
    m[i2u] <= i6s;
    q0 <= ((i31s * ((i7u > PU) < i31s)) - ({i12u, i4s} ~^ ((i5s > i31u) >= i7u)));
    q1 <= ((((i1u) * (i5u)) ? i5s : ((i32s << i16s[13]) && i12u)) % ({i4s, 7'(i1s)} ^ i4s[2:1]));
    case (((2'(i2u[0:0]) ~^ byte'(i3u)) ? {i5u, i4s} : i1s)) $unsigned('1): q2 <= int'(i5u); int'(((i9u) >= (m[3]))), 31: q2 <= i2s; default: q2 <= i12s; endcase
    q3 <= ~|(($unsigned(i2s) | i16s));
    v4 = i16s[11:5]; v4 <<= (((i4s >= i2s[1:1])) + ((i31s & i32s[28:19]))); q4 <= v4;
    q5 <= ((i5s << 8) === (((12'd2 ** int'(i2s))) ^ ((i5u[2:0] ? (i9u ? i2s : i7u) : PU))));
  end
endmodule

module case_268200683_u3_c0 #(P0 = 1, parameter signed [2:0] P1 = '1) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic integer f(input integer a, input integer b); integer s, i; begin s = 0; case (a & 3) 0: s = b; 1: s = s + 1; 2: s = 7; endcase f = s; end endfunction
  localparam shortint L0 = (4'(P0) && byte'(P0));
  localparam W = (L0 & 7) + 1;
  wire [15:0] g;
  generate case (L0) 2: assign g = d + 2; 4'shf: assign g = d ^ 5; default: assign g = d - 3; endcase endgenerate
  reg [((L0 << 4)) & 7:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= P0; z <= d * P1; end
  assign y = {L0 ? d : 3} + g;
  assign v = q + (z << 4);
endmodule
module case_268200683_u3_c1 #(P0 = '1) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic integer f(input integer a, input integer b); integer s, i; begin s = 0; unique if ((a & 1) == 1) s = 1; else if ((b & 1) == 1) s = 2; else s = 4; f = s; end endfunction
  localparam logic signed [5:0] L0 = P0;
  localparam [9:0] L1 = L0;
  localparam W = (L1 & 7) + 1;
  wire [15:0] g;
  generate if (L1) assign g = d + 1; else assign g = ~d; endgenerate
  reg [((L1 ? 6 : L0)) ? 5 : 2:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= f(d, L1); z <= {L1, a}; end
  assign y = {L1 ? d : 3} + g;
  assign v = q + (z << 4);
endmodule
module case_268200683_u3(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y0_1, output [40:0] v0_1, output [40:0] y0_2, output [40:0] v0_2, output [40:0] y1_0, output [40:0] v1_0, output [40:0] y1_1, output [40:0] v1_1, output [40:0] y1_2, output [40:0] v1_2, output reg [7:0] r0, output reg [12:0] r1, output reg [4:0] r2, output reg [12:0] r3); // verilator no_inline_module

  case_268200683_u3_c0 u0_0(clk, a, d ^ e, y0_0, v0_0);
  case_268200683_u3_c0 #(.P0(2'h1), .P1(1'sh1)) u0_1(clk, a, d, y0_1, v0_1);
  case_268200683_u3_c0 #(16'shc625, 16'h6e) u0_2(clk, a, d ^ e, y0_2, v0_2);
  case_268200683_u3_c1 u1_0(clk, a, d, y1_0, v1_0);
  case_268200683_u3_c1 #(.P0(9)) u1_1(clk, a, d, y1_1, v1_1);
  case_268200683_u3_c1 u1_2(clk, a, d ^ e, y1_2, v1_2);
  always @(posedge clk) begin
    r0 <= (d | 8'h0) / (d + 8'd0);
    r1 <= {a, d[7:0] / (d ^ 8'd0)};
    r2 <= (~(~d) / (1'b1 ? e : 8'd3)) + e;
    r3 <= ((d ^ 8'd0) / (1'b1 ? d : 8'd3)) + e;
  end
endmodule

module case_268200683(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [1191:0] o);
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk | ~open2;
  wire [23:0] bus0 = {d, e};
  wire [40:0] w0_y0_0;
  wire [40:0] w0_v0_0;
  wire [40:0] w0_y0_1;
  wire [40:0] w0_v0_1;
  wire [40:0] w0_y0_2;
  wire [40:0] w0_v0_2;
  wire [40:0] w0_y1_0;
  wire [40:0] w0_v1_0;
  wire [40:0] w0_y1_1;
  wire [40:0] w0_v1_1;
  wire [8:0] w0_r0;
  wire [4:0] w0_r1;
  wire [8:0] w0_r2;
  wire [8:0] w0_r3;
  case_268200683_u0 u0(.clk(clk2), .a(bus0[15:15]), .d(bus0[16:9]), .e(bus0[18:11]), .y0_0(w0_y0_0), .v0_0(w0_v0_0), .y0_1(w0_y0_1), .v0_1(w0_v0_1), .y0_2(w0_y0_2), .v0_2(w0_v0_2), .y1_0(w0_y1_0), .v1_0(w0_v1_0), .y1_1(w0_y1_1), .v1_1(w0_v1_1), .r0(w0_r0), .r1(w0_r1), .r2(w0_r2), .r3(w0_r3));
  wire [465:0] bus1 = {w0_y0_0, w0_v0_0, w0_y0_1, w0_v0_1, w0_y0_2, w0_v0_2, w0_y1_0, w0_v1_0, w0_y1_1, w0_v1_1, w0_r0, w0_r1, w0_r2, w0_r3, bus0};
  wire [10:0] w1_q0;
  wire [31:0] w1_q1;
  wire [4:0] w1_q2;
  wire [2:0] w1_q3;
  wire [39:0] w1_q4;
  wire [5:0] w1_q5;
  case_268200683_u1 u1(.clk(clk2), .a1(bus1[373:373]), .a3(bus1[362:360]), .a5(bus1[83:79]), .a8(bus1[412:405]), .a33(bus1[189:157]), .s1(bus1[390:390]), .s3(bus1[223:221] ^ {d, e}), .s5(bus1[188:184] ^ {d, e}), .s8(bus1[446:439]), .s33(bus1[406:374]), .q0(w1_q0), .q1(w1_q1), .q2(w1_q2), .q3(w1_q3), .q4(w1_q4), .q5(w1_q5));
  wire [562:0] bus2 = {w1_q0, w1_q1, w1_q2, w1_q3, w1_q4, w1_q5, bus1};
  wire [47:0] w2_q0;
  wire [6:0] w2_q1;
  wire [0:0] w2_q2;
  wire [31:0] w2_q3;
  wire [7:0] w2_q4;
  wire [1:0] w2_q5;
  case_268200683_u2 u2(.clk(clk2), .i1u(bus2[517:517]), .i1s(bus2[452:452]), .i2u(bus2[190:189]), .i2s(bus2[493:492]), .i3u(bus2[71:69]), .i3s(bus2[41:39]), .i4u(bus2[467:464]), .i4s(bus2[162:159]), .i5u(bus2[557:553]), .i5s(bus2[261:257]), .i6u(bus2[284:279]), .i6s(bus2[385:380] ^ {d, e}), .i7u(bus2[18:12] ^ {d, e}), .i7s(bus2[172:166]), .i9u(bus2[52:44]), .i9s(bus2[114:106]), .i12u(bus2[161:150]), .i12s(bus2[172:161]), .i16u(bus2[286:271] ^ {d, e}), .i16s(bus2[152:137]), .i31u(bus2[82:52]), .i31s(bus2[299:269]), .i32u(bus2[51:20]), .i32s(bus2[412:381]), .i33u(bus2[216:184]), .i33s(bus2[368:336]), .q0(w2_q0), .q1(w2_q1), .q2(w2_q2), .q3(w2_q3), .q4(w2_q4), .q5(w2_q5));
  wire [660:0] bus3 = {w2_q0, w2_q1, w2_q2, w2_q3, w2_q4, w2_q5, bus2};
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
  wire [40:0] w3_y1_2;
  wire [40:0] w3_v1_2;
  wire [7:0] w3_r0;
  wire [12:0] w3_r1;
  wire [4:0] w3_r2;
  wire [12:0] w3_r3;
  case_268200683_u3 u3(.clk(clk2), .a(bus3[71:71] ^ {d, e}), .d(bus3[220:213] ^ {d, e}), .e(bus3[553:546]), .y0_0(w3_y0_0), .v0_0(w3_v0_0), .y0_1(w3_y0_1), .v0_1(w3_v0_1), .y0_2(w3_y0_2), .v0_2(w3_v0_2), .y1_0(w3_y1_0), .v1_0(w3_v1_0), .y1_1(w3_y1_1), .v1_1(w3_v1_1), .y1_2(w3_y1_2), .v1_2(w3_v1_2), .r0(w3_r0), .r1(w3_r1), .r2(w3_r2), .r3(w3_r3));
  assign o = {w3_y0_0, w3_v0_0, w3_y0_1, w3_v0_1, w3_y0_2, w3_v0_2, w3_y1_0, w3_v1_0, w3_y1_1, w3_v1_1, w3_y1_2, w3_v1_2, w3_r0, w3_r1, w3_r2, w3_r3, bus3};
endmodule
