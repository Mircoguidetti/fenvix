module case_10208456_u0(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [7:0] ka, input [0:7] kb, input [63:0] d, output reg [3:0] q0, output reg [0:0] q1);
  reg [3:0] m0 [19:8];
  reg [0:0] m1 [45:30];
  always @(posedge clk) begin
    m0[8 + (d[15:8] % 12)] <= d[3:0];
    q0 <= m0[~i2s];
    m1[30 + (d[15:8] % 16)] <= d[0:0];
    q1 <= m1[{i6s, 1'b0}];
  end
endmodule

module case_10208456_u1(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [7:0] p);
  reg [5:0] q1;
  always @(posedge clk) if (en) q1 <= (q1 - d);
  reg div2 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) div2 <= 0; else div2 <= ~div2;
  reg div3; always @(posedge clk or negedge rst_n) if (!rst_n) div3 <= 0; else div3 <= ~div3;
  reg div4; always @(posedge clk or negedge rst_n) if (!rst_n) div4 <= 0; else div4 <= ~div4;
  reg [5:0] l5; always @* if (!en) l5 = (e | 6'h2a);
  reg f6 = 1; always @(posedge div2 or negedge rst_n) if (!rst_n) f6 <= 0; else f6 <= div2;
  wire r7 = rst_n | f6;
  reg f8 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) f8 <= 1; else f8 <= (~en);
  reg [5:0] s9; always @(e) s9 = e & l5;
  reg [5:0] q10 = 6'h2a;
  always @(posedge clk) if (e[4]) q10 <= (f8 ? q10 : q1);
  reg [5:0] l11; always @* if (div4) l11 = (s9 + 6'h2a);
  reg f12; always @(posedge div4 or negedge rst_n) if (!rst_n) f12 <= 1; else f12 <= f8;
  reg [5:0] q13;
  always @(posedge div3) q13 <= e;
  assign o = {q1, l5, s9, q10, l11, q13}; assign p = {en, sel, div2, div3, div4, f6, f8, f12};
endmodule

module case_10208456(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [72:0] o);
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  wire [23:0] bus0 = {d, e};
  wire [3:0] w0_q0;
  wire [0:0] w0_q1;
  case_10208456_u0 u0(.clk(clk2), .i1u(bus0[7:7]), .i1s(bus0[17:17] ^ {d, e}), .i2u(bus0[20:19]), .i2s(bus0[5:4] ^ {d, e}), .i3u(bus0[11:9]), .i3s(bus0[22:20] ^ {d, e}), .i4u(bus0[18:15] ^ {d, e}), .i4s(bus0[12:9]), .i5u(bus0[10:6]), .i5s(bus0[4:0]), .i6u(bus0[7:2]), .i6s(bus0[21:16]), .i7u(bus0[16:10]), .i7s(bus0[15:9]), .ka(bus0[19:12]), .kb(bus0[11:4]), .d(bus0[23:0]), .q0(w0_q0), .q1(w0_q1));
  wire [28:0] bus1 = {w0_q0, w0_q1, bus0};
  wire [35:0] w1_o;
  wire [7:0] w1_p;
  case_10208456_u1 u1(.clk(clk), .clk2(gate), .rst_n(rst_n), .en(bus1[8:8]), .sel(bus1[12:12]), .d(bus1[7:2]), .e(bus1[25:20] ^ {d, e}), .o(w1_o), .p(w1_p));
  wire some1 = w1_o[0];
  assign o = {w1_o, w1_p, bus1};
endmodule
