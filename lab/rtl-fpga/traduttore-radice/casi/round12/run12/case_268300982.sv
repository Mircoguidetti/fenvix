module case_268300982_u0_c0 #(parameter bit [1:0] P0 = 33'sh1c0838748, parameter integer P1 = 1'b1) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic int f(input int a, input int b); int s, i; begin s = 0; unique if ((a & 1) == 1) s = 1; else if ((b & 1) == 1) s = 2; else s = 4; f = s; end endfunction
  localparam shortreal L0 = !($bits(P0));
  localparam logic signed [2:0] L1 = P1;
  localparam integer L2 = P0;
  localparam W = (P1 & 7) + 1;
  wire [15:0] g;
  assign g = {W{a}} + d;
  reg [((1'sh0 * L2)) & 7:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= d > P1; z <= f(d, P1); end
  assign y = {d + P1} + g;
  assign v = q + (z << 4);
endmodule
module case_268300982_u0_c1 #(parameter shortreal P0 = 3.49, parameter int P1 = -1, parameter P2 = 4'h8) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function automatic integer f(input integer a, input integer b); integer s, i; begin s = a; unique if ((a & 1) == 1) s = 1; else if ((b & 1) == 1) s = 2; else s = 4; f = s; end endfunction
  localparam real L0 = ((7 & P1) << 2);
  localparam integer L1 = 9;
  localparam W = (int'(L0 * 3) & 7) + 1;
  wire [15:0] g;
  generate if ($clog2(P2)) assign g = d + 1; else assign g = ~d; endgenerate
  reg [W-1:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= d[int'(L0 * 3) & 7]; z <= {int'(L0 * 3), a}; end
  assign y = {d > int'(P0)} + g;
  assign v = q + (z << 4);
endmodule
module case_268300982_u0(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output [40:0] y1_0, output [40:0] v1_0, output [40:0] y1_1, output [40:0] v1_1, output reg [8:0] r0, output reg [12:0] r1, output reg [12:0] r2, output reg [8:0] r3);
  case_268300982_u0_c0 u0_0(clk, a, d ^ e, y0_0, v0_0);
  case_268300982_u0_c1 u1_0(clk, a, d ^ e, y1_0, v1_0);
  case_268300982_u0_c1 #(3.49, 3, 33'h13e40be45) u1_1(clk, a, d, y1_1, v1_1);
  always @(posedge clk) begin
    r0 <= d[7:0] / (e == 8'd0 ? 8'd0 : e);
    r1 <= {a, d / (e | 8'h0)};
    r2 <= (d == 8'd0 ? 8'd0 : d) / ~(~d);
    r3 <= {a, (d ^ 8'd0) / e};
  end
endmodule

module Mu2(input c, input [5:0] x, output [5:0] y, output k);
  /* verilator no_inline_module */
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n <= n + 1; if (n[0]) q <= x ^ 6'd5; end assign y = q; assign k = n[1];
endmodule
module case_268300982_u2(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [23:0] o, output [4:0] p);
  reg [2:0] a1_n = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a1_n = 0; else a1_n = a1_n + 1; wire a1 = a1_n[1];
  wire [5:0] u2_y; wire u2_k; Mu2 u2(.c(clk), .x(d), .y(u2_y), .k(u2_k));
  reg [5:0] t3; always @(posedge clk) t3 = t3;
  reg [5:0] q4;
  always @(posedge clk) q4 <= (e + 6'd5);
  reg div5; always @(posedge clk or negedge rst_n) if (!rst_n) div5 <= 0; else div5 <= ~div5;
  reg [5:0] q6;
  always @(negedge clk) if (u2_k) q6 <= (e | t3);
  assign o = {u2_y, t3, q4, q6}; assign p = {en, sel, a1, u2_k, div5};
endmodule

module case_268300982_u3_c3 #(parameter P = 15, parameter W = 3) (input clk, input [W-1:0] x, input [2:0] y, output reg [8:0] o);
  always @(posedge clk) o <= x + P;
endmodule
module case_268300982_u3(input clk, input rst, input rst_n, input [0:0] a, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [31:0] g, output reg [11:0] q0, output reg signed [2:0] q1, output reg signed [7:0] q2, output reg signed [11:0] q3);
  function automatic signed [7:0] f0(input [4:0] x, input signed [3:0] y); reg signed [8:0] t; begin t = -1; case (y[1:0]) 0: t = x * y; default: ; endcase if (x < 2) f0 = t; else f0 = ~t; end endfunction
  always @(posedge clk) q0 <= f0(((g << 4) >> 0), (($signed(b) ? c : 4'd8) >> 1)) + f0(c, e);
  genvar i1; wire [19:0] v1; generate for (i1 = 0; i1 < 4; i1 = i1 + 1) begin : g1
    reg [4:0] r; always @(posedge clk) if (d[i1]) r <= b ^ i1;
    end endgenerate
  always @(posedge clk) q1 <= {g1[3].r, g1[2].r, g1[1].r, g1[0].r};
  function automatic [11:0] f2(input signed [7:0] x, input signed [3:0] y); reg [15:0] t; begin t = x; case (y[1:0]) 0: t = x + y; 1: t = x * y; default: ; endcase if (x == y) f2 = t; else f2 = t - y; end endfunction
  always @(posedge clk) q2 <= f2(((d << 1) != (-4 ? {e, b} : a)), ($signed(d) >> 3)) + f2(c, e);
  wire signed [15:0] w3; case_268300982_u3_c3 #(.P(4'sd12)) u3 (.clk(clk), .x(d), .y(c[3:1]), .o(w3));
  always @(posedge clk) q3 <= w3;
endmodule

module case_268300982(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [667:0] o);
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk | ~open2;
  wire [23:0] bus0 = {d, e};
  wire [40:0] w0_y0_0;
  wire [40:0] w0_v0_0;
  wire [40:0] w0_y1_0;
  wire [40:0] w0_v1_0;
  wire [40:0] w0_y1_1;
  wire [40:0] w0_v1_1;
  wire [8:0] w0_r0;
  wire [12:0] w0_r1;
  wire [12:0] w0_r2;
  wire [8:0] w0_r3;
  case_268300982_u0 u0(.clk(clk), .a(bus0[15:15]), .d(bus0[7:0]), .e(bus0[11:4]), .y0_0(w0_y0_0), .v0_0(w0_v0_0), .y1_0(w0_y1_0), .v1_0(w0_v1_0), .y1_1(w0_y1_1), .v1_1(w0_v1_1), .r0(w0_r0), .r1(w0_r1), .r2(w0_r2), .r3(w0_r3));
  wire some0 = w0_y0_0[0];
  wire [313:0] bus1 = {w0_y0_0, w0_v0_0, w0_y1_0, w0_v1_0, w0_y1_1, w0_v1_1, w0_r0, w0_r1, w0_r2, w0_r3, bus0};
  wire [40:0] w1_y0_0;
  wire [40:0] w1_v0_0;
  wire [40:0] w1_y1_0;
  wire [40:0] w1_v1_0;
  wire [40:0] w1_y1_1;
  wire [40:0] w1_v1_1;
  wire [8:0] w1_r0;
  wire [12:0] w1_r1;
  wire [12:0] w1_r2;
  wire [8:0] w1_r3;
  case_268300982_u0 u1(.clk(clk), .a(bus1[58:58]), .d(bus1[40:33]), .e(bus1[270:263]), .y0_0(w1_y0_0), .v0_0(w1_v0_0), .y1_0(w1_y1_0), .v1_0(w1_v1_0), .y1_1(w1_y1_1), .v1_1(w1_v1_1), .r0(w1_r0), .r1(w1_r1), .r2(w1_r2), .r3(w1_r3));
  wire [603:0] bus2 = {w1_y0_0, w1_v0_0, w1_y1_0, w1_v1_0, w1_y1_1, w1_v1_1, w1_r0, w1_r1, w1_r2, w1_r3, bus1};
  wire [23:0] w2_o;
  wire [4:0] w2_p;
  case_268300982_u2 u2(.clk(clk), .clk2(clk), .rst_n(rst_n), .en(bus2[401:401]), .sel(bus2[147:147]), .d(bus2[114:109]), .e(bus2[200:195] ^ {d, e}), .o(w2_o), .p(w2_p));
  wire [632:0] bus3 = {w2_o, w2_p, bus2};
  wire [11:0] w3_q0;
  wire [2:0] w3_q1;
  wire [7:0] w3_q2;
  wire [11:0] w3_q3;
  case_268300982_u3 u3(.clk(clk), .rst(~bus3[494]), .rst_n(bus3[255]), .a(bus3[374:374]), .b(bus3[507:504]), .c(bus3[450:447]), .d(bus3[467:460]), .e(bus3[65:58]), .f(bus3[187:175] ^ {d, e}), .g(bus3[320:289]), .q0(w3_q0), .q1(w3_q1), .q2(w3_q2), .q3(w3_q3));
  assign o = {w3_q0, w3_q1, w3_q2, w3_q3, bus3};
endmodule
