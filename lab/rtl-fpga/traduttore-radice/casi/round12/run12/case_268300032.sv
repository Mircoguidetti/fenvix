module case_268300032_u0_c0 #(parameter P0 = 9) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);
  function integer f(input integer a, input integer b); integer s, i; begin s = 0; for (i = 0; i < 4; i = i + 1) if (a[i]) s = i; f = s; end endfunction
  localparam L0 = P0;
  localparam L1 = L0;
  localparam W = (L1 & 7) + 1;
  wire [15:0] g;
  assign g = {W{a}} + d;
  reg [W-1:0] q; reg [W:0] z;
  always @(posedge clk) begin q <= d + L1; z <= $signed(d) < L1; end
  assign y = {d > L1} + g;
  assign v = q + (z << 4);
endmodule
module case_268300032_u0(input clk, input a, input [7:0] d, input [7:0] e, output [40:0] y0_0, output [40:0] v0_0, output reg [7:0] r0, output reg [4:0] r1, output reg [12:0] r2, output reg [7:0] r3);
  case_268300032_u0_c0 u0_0(clk, a, d ^ e, y0_0, v0_0);
  always @(posedge clk) begin
    r0 <= $signed({d[7:4], d[3:0]}) / $signed(e);
    r1 <= d[7:0] / ~(~e);
    r2 <= {a, (8'hff & e) / (1'b1 ? e : 8'd3)};
    r3 <= {a, {d[7:4], d[3:0]} / (d ^ 8'd0)};
  end
endmodule

module case_268300032_u1(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [7:0] ka, input [0:7] kb, input [63:0] d, output reg [7:0] q0, output reg [0:0] q1); // verilator no_inline_module

  reg [7:0] m0 [8:9];
  reg [0:0] m1 [2:2];
  always @(posedge clk) begin
    m0[i5u] <= d[7:0];
    q0 <= m0[8 + (d[15:8] % 2)];
    m1[i4s] <= d[0:0];
    q1 <= m1[2 + (d[15:8] % 1)];
  end
endmodule

module case_268300032(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [148:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  wire [23:0] bus0 = {d, e};
  wire [40:0] w0_y0_0;
  wire [40:0] w0_v0_0;
  wire [7:0] w0_r0;
  wire [4:0] w0_r1;
  wire [12:0] w0_r2;
  wire [7:0] w0_r3;
  case_268300032_u0 u0(.clk(clk), .a(bus0[5:5] ^ {d, e}), .d(bus0[14:7]), .e(bus0[9:2] ^ {d, e}), .y0_0(w0_y0_0), .v0_0(w0_v0_0), .r0(w0_r0), .r1(w0_r1), .r2(w0_r2), .r3(w0_r3));
  wire [139:0] bus1 = {w0_y0_0, w0_v0_0, w0_r0, w0_r1, w0_r2, w0_r3, bus0};
  wire [7:0] w1_q0;
  wire [0:0] w1_q1;
  case_268300032_u1 u1(.clk(half), .i1u(bus1[125:125]), .i1s(bus1[23:23]), .i2u(bus1[23:22]), .i2s(bus1[88:87]), .i3u(bus1[15:13]), .i3s(bus1[40:38]), .i4u(bus1[126:123]), .i4s(bus1[29:26] ^ {d, e}), .i5u(bus1[41:37]), .i5s(bus1[45:41] ^ {d, e}), .i6u(bus1[128:123] ^ {d, e}), .i6s(bus1[12:7]), .i7u(bus1[32:26]), .i7s(bus1[61:55]), .ka(bus1[76:69] ^ {d, e}), .kb(bus1[79:72]), .d(bus1[136:73]), .q0(w1_q0), .q1(w1_q1));
  assign o = {w1_q0, w1_q1, bus1};
endmodule
