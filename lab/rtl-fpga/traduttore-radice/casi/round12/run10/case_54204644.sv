module case_54204644_u0(input clk, input rst, input rst_n, input [0:0] a, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [31:0] g, output reg signed [7:0] q0, output reg [7:0] q1, output reg [7:0] q2, output reg [32:0] q3); // verilator no_inline_module

  genvar i0; wire [5:0] v0; generate for (i0 = 0; i0 < 3; i0 = i0 + 1) begin : g0
    reg [1:0] r = 3; always @(negedge clk) if (d[i0]) r <= d >> i0;
    end endgenerate
  always @(posedge clk) q0 <= {g0[2].r, g0[1].r, g0[0].r};
  wire [3:0] h1; wire [7:0] l1; assign {h1, l1} = {g, b};
  always @(negedge clk) q1 <= h1 - l1;
  reg [6:0] r2;
  always @(posedge clk or negedge rst_n) if (!rst_n) r2 <= 7'd0; else r2 <= ((r2 >>> 3) * ($signed(f) << 3));
  always @(posedge clk) q2 <= r2;
  wire signed [8:0] h3; wire signed [2:0] l3; assign {h3, l3} = (b - d[7:6]);
  always @(posedge clk) q3 <= h3 - l3;
endmodule

module case_54204644_u1(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input int n, input byte by, input [7:0] fp, input [63:0] d, output reg [0:0] q0, output reg [1:0] q1, output reg signed [1:3] q2);
  typedef struct packed {logic [2:0] a; logic [4:0] b;} st; typedef enum logic [1:0] {A, B, C, D} en;
  reg [4:0] mi [0:9];
  function [4:0] fz(input [4:0] x); fz = x + 1; endfunction
  reg signed [3:11] x0;
  en x1 [10:8];
  always @(posedge clk) begin
    mi[d[3:0] % 10] <= d[12:8];
    x0 <= d;
    q0 <= x0[{2{i5u}} -: 1];
    x1[i7u] <= en'(d[1:0]);
    q1 <= x1[8 + (d[23:16] % 3)];
    if (d[15]) q2[((i1s - fp[i5u]) >>> 2) +: 3] <= d[2:0];
  end
endmodule

module case_54204644(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [86:0] o);
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [7:0] w0_q0;
  wire [7:0] w0_q1;
  wire [7:0] w0_q2;
  wire [32:0] w0_q3;
  case_54204644_u0 u0(.clk(clk2), .rst(~rst_n), .rst_n(bus0[6]), .a(bus0[9:9]), .b(bus0[14:11]), .c(bus0[18:15] ^ {d, e}), .d(bus0[10:3]), .e(bus0[8:1]), .f(bus0[12:0] ^ {d, e}), .g(bus0[23:0]), .q0(w0_q0), .q1(w0_q1), .q2(w0_q2), .q3(w0_q3));
  wire [80:0] bus1 = {w0_q0, w0_q1, w0_q2, w0_q3, bus0};
  wire [0:0] w1_q0;
  wire [1:0] w1_q1;
  wire [2:0] w1_q2;
  case_54204644_u1 u1(.clk(clk2), .i1u(bus1[0:0]), .i1s(bus1[15:15] ^ {d, e}), .i2u(bus1[67:66]), .i2s(bus1[60:59] ^ {d, e}), .i3u(bus1[34:32] ^ {d, e}), .i3s(bus1[8:6]), .i4u(bus1[55:52] ^ {d, e}), .i4s(bus1[75:72]), .i5u(bus1[42:38]), .i5s(bus1[24:20]), .i6u(bus1[12:7]), .i6s(bus1[33:28]), .i7u(bus1[64:58] ^ {d, e}), .i7s(bus1[9:3]), .n(bus1[71:40]), .by(bus1[16:9]), .fp(bus1[43:36]), .d(bus1[73:10]), .q0(w1_q0), .q1(w1_q1), .q2(w1_q2));
  assign o = {w1_q0, w1_q1, w1_q2, bus1};
endmodule
