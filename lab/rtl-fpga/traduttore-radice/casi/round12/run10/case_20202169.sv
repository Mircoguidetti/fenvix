module case_20202169_u0(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [2:0] p);
  wire mclk1 = sel ? clk : clk;
  wire [5:0] w2 = d;
  reg [5:0] q3;
  always @(posedge clk or negedge rst_n) if (!rst_n) q3 <= 6'd63; else if ((~en)) q3 <= q3;
  reg [5:0] q4 = 6'd0;
  always @(posedge clk) if (w2[1]) q4 <= (w2 | 6'd63);
  wire [5:0] w5 = (d - w2);
  reg f6 = 0; always @(posedge mclk1 or negedge rst_n) if (!rst_n) f6 <= 0; else f6 <= en;
  reg [5:0] q7 = 6'd5;
  always @(posedge clk) q7 <= (q7 - w2);
  reg [1:0] r8_s; always @(posedge clk or negedge rst_n) if (!rst_n) r8_s <= 0; else r8_s <= {r8_s[0], 1'b1}; wire r8 = r8_s[1];
  reg [5:0] q9 = 6'd63;
  always_ff @(posedge mclk1 iff w2[0]) q9 <= (d & q7);
  assign o = {w2, q3, q4, w5, q7, q9}; assign p = {en, sel, f6};
endmodule

module case_20202169_u3(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input int n, input byte by, input [7:0] fp, input [63:0] d, output reg signed [8:9] q0, output reg [0:0] q1, output reg signed [6:3] q2);
  typedef struct packed {logic [2:0] a; logic [4:0] b;} st; typedef enum logic [1:0] {A, B, C, D} en;
  reg [4:0] mi [0:9];
  function [4:0] fz(input [4:0] x); fz = x + 1; endfunction
  reg [2:4] x1 [18:3];
  always @(posedge clk) begin
    mi[d[3:0] % 10] <= d[12:8];
    if (d[11]) q0[(-(!i3u)) -: 1] <= d[0:0];
    x1[3 + (d[23:16] % 16)] <= d;
    q1 <= x1[((d[9] ? (by - i4s) : (i4u - i7s)) / 4)][i7u];
    if (d[52]) q2[((^i6u) >>> 2) +: 4] <= d[3:0];
  end
endmodule

module case_20202169(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [147:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [35:0] w0_o;
  wire [2:0] w0_p;
  case_20202169_u0 u0(.clk(clk), .clk2(half), .rst_n(late[1]), .en(bus0[2:2] ^ {d, e}), .sel(bus0[1:1] ^ {d, e}), .d(bus0[22:17]), .e(bus0[19:14]), .o(w0_o), .p(w0_p));
  wire some0 = w0_o[0];
  wire [62:0] bus1 = {w0_o, w0_p, bus0};
  wire [35:0] w1_o;
  wire [2:0] w1_p;
  case_20202169_u0 u1(.clk(~clk), .clk2(clk), .rst_n(bus1[54]), .en(bus1[56:56] ^ {d, e}), .sel(bus1[56:56]), .d(bus1[47:42]), .e(bus1[6:1]), .o(w1_o), .p(w1_p));
  wire some1 = w1_o[0];
  wire [101:0] bus2 = {w1_o, w1_p, bus1};
  wire [35:0] w2_o;
  wire [2:0] w2_p;
  case_20202169_u0 u2(.clk(half), .clk2(clk2), .rst_n(bus2[36]), .en(bus2[20:20]), .sel(bus2[34:34]), .d(bus2[90:85]), .e(bus2[87:82]), .o(w2_o), .p(w2_p));
  wire [140:0] bus3 = {w2_o, w2_p, bus2};
  wire [1:0] w3_q0;
  wire [0:0] w3_q1;
  wire [3:0] w3_q2;
  case_20202169_u3 u3(.clk(half), .i1u(bus3[28:28]), .i1s(bus3[96:96]), .i2u(bus3[58:57]), .i2s(bus3[24:23]), .i3u(bus3[73:71]), .i3s(bus3[87:85]), .i4u(bus3[127:124] ^ {d, e}), .i4s(bus3[129:126]), .i5u(bus3[105:101]), .i5s(bus3[107:103]), .i6u(bus3[135:130]), .i6s(bus3[54:49] ^ {d, e}), .i7u(bus3[104:98]), .i7s(bus3[107:101]), .n(bus3[38:7]), .by(bus3[97:90]), .fp(bus3[104:97] ^ {d, e}), .d(bus3[74:11]), .q0(w3_q0), .q1(w3_q1), .q2(w3_q2));
  assign o = {w3_q0, w3_q1, w3_q2, bus3};
endmodule
