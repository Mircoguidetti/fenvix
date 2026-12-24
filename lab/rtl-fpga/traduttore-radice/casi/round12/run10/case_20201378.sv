module case_20201378_u0(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input int n, input byte by, input [7:0] fp, input [63:0] d, output reg [0:0] q0, output reg signed [3:15] q1, output reg signed [7:3] q2);
  typedef struct packed {logic [2:0] a; logic [4:0] b;} st; typedef enum logic [1:0] {A, B, C, D} en;
  reg [4:0] mi [0:9];
  function [4:0] fz(input [4:0] x); fz = x + 1; endfunction
  reg [2:14] x0 [14:2];
  always @(posedge clk) begin
    mi[d[3:0] % 10] <= d[12:8];
    x0[2 + (d[23:16] % 13)] <= d;
    q0 <= x0[(!fp[(i3u && i5s)])][i5s];
    if (d[9]) q1[($unsigned($unsigned(i4u)) | (!$unsigned(i5u))) -: 5] <= d[4:0];
    if (d[0]) q2[((!i4s) & 12) -: 5] <= d[4:0];
  end
endmodule

module case_20201378_u1(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [3:0] p); // verilator no_inline_module

  reg [5:0] q1;
  always @(posedge clk or negedge rst_n) if (!rst_n) q1 <= d; else if ((~en)) q1 <= (q1 | 6'd63);
  wire gclk2 = clk & en;
  reg f4 = 1; always @(posedge gclk2 or negedge rst_n) if (!rst_n) f4 <= 1; else f4 <= (~en);
  reg [5:0] s5; always @(d) s5 = d ^ d;
  reg f6; always @(posedge clk) f6 <= sel;
  reg [5:0] q7;
  always @(posedge clk or negedge rst_n) if (!rst_n) q7 <= 6'd0; else if ((en | e[0])) q7 <= (f4 ? q1 : q1);
  wire mclk8 = f4 ? gclk2 : ~clk;
  reg [5:0] l9; always @* if (f6) l9 = (q7 ^ q1);
  reg [5:0] l10; always_latch if (!sel) l10 = s5;
  reg [5:0] q11;
  always @(posedge mclk8) if (f4) q11 <= q11;
  assign o = {q1, s5, q7, l9, l10, q11}; assign p = {en, sel, f4, f6};
endmodule

module case_20201378_u2_c3 #(parameter signed [5:0] P = 17, parameter W = 8) (input clk, input [W-1:0] x, input signed [0:0] y, output reg [33:0] o);
  reg [W-1:0] t = P; always @(posedge clk) begin t <= t + x; o <= t ^ y; end
endmodule
module case_20201378_u2(input clk, input rst, input rst_n, input [0:0] a, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [31:0] g, output reg [2:0] q0, output reg [32:0] q1, output reg [19:0] q2, output reg [0:0] q3);
  reg signed [4:0] x0, y0; always @(posedge clk) begin x0 = ((g[25:16] != d) - (b & e)); if (a) x0[3:0] = (e | (c[3:0] + x0)); y0 = x0 - c; q0 <= y0; end
  reg [4:0] x1, y1; always @(posedge clk) begin x1 = (c[3:2] * (c >= g)); if ((5'sd12 << 0)) x1[3:0] = (({e, b} << 3) - (f << 2)); y1 = x1 - 5; q1 <= y1 >>> 2; end
  reg [8:0] t2; always @* begin t2 = 2; casez (4'(((g * f) >> 2))) 4'b?0?0: t2 = ((-5 ? a : 1) & (f < g)); 4'b01?1: t2 = ((c >= g) + (4'd9 + a)); 4'b?001: t2 = 5'sd10; 4'b001?: t2 = {f, b}; 4'b1010: t2 = (($signed(e) ^ a) ? (e ? e : g) : $signed(b)); default: ; endcase end
  always @(posedge clk) q2 <= t2;
  wire [6:0] w3; case_20201378_u2_c3 #(.W(11), .P(57)) u3 (.clk(clk), .x(((e * e[7:7]) & (g | e))), .y((5'sd10 ? ~(f) : g)), .o(w3));
  always @(posedge clk) q3 <= w3;
endmodule

module case_20201378(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [139:0] o);
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [0:0] w0_q0;
  wire [12:0] w0_q1;
  wire [4:0] w0_q2;
  case_20201378_u0 u0(.clk(clk), .i1u(bus0[23:23]), .i1s(bus0[0:0]), .i2u(bus0[12:11]), .i2s(bus0[9:8]), .i3u(bus0[20:18]), .i3s(bus0[23:21]), .i4u(bus0[23:20] ^ {d, e}), .i4s(bus0[23:20]), .i5u(bus0[12:8]), .i5s(bus0[15:11]), .i6u(bus0[14:9]), .i6s(bus0[19:14]), .i7u(bus0[18:12]), .i7s(bus0[21:15]), .n(bus0[23:0]), .by(bus0[7:0] ^ {d, e}), .fp(bus0[22:15] ^ {d, e}), .d(bus0[23:0]), .q0(w0_q0), .q1(w0_q1), .q2(w0_q2));
  wire some0 = w0_q0[0];
  wire [42:0] bus1 = {w0_q0, w0_q1, w0_q2, bus0};
  wire [35:0] w1_o;
  wire [3:0] w1_p;
  case_20201378_u1 u1(.clk(some0), .clk2(some0), .rst_n(late[1]), .en(bus1[18:18]), .sel(bus1[8:8]), .d(bus1[41:36]), .e(bus1[5:0]), .o(w1_o), .p(w1_p));
  wire some1 = w1_o[0];
  wire [82:0] bus2 = {w1_o, w1_p, bus1};
  wire [2:0] w2_q0;
  wire [32:0] w2_q1;
  wire [19:0] w2_q2;
  wire [0:0] w2_q3;
  case_20201378_u2 u2(.clk(clk), .rst(~rst_n), .rst_n(rst_n), .a(bus2[71:71] ^ {d, e}), .b(bus2[8:5] ^ {d, e}), .c(bus2[18:15] ^ {d, e}), .d(bus2[37:30]), .e(bus2[69:62]), .f(bus2[62:50]), .g(bus2[74:43]), .q0(w2_q0), .q1(w2_q1), .q2(w2_q2), .q3(w2_q3));
  assign o = {w2_q0, w2_q1, w2_q2, w2_q3, bus2};
endmodule
