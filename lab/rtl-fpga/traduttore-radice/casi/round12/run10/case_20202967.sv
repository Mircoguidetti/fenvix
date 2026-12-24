module case_20202967_u0(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input int n, input byte by, input [7:0] fp, input [63:0] d, output reg [19:0] q0, output reg signed [0:8] q1, output reg [2:0] q2);
  typedef struct packed {logic [2:0] a; logic [4:0] b;} st; typedef enum logic [1:0] {A, B, C, D} en;
  reg [4:0] mi [0:9];
  function [4:0] fz(input [4:0] x); fz = x + 1; endfunction
  reg [20:1] x0;
  always @(*) begin x0 = 20'd0; x0[((i6s >> i2u) >> 2)] = 1; x0[((^i5s) * 2)] = d[7]; end
  always @(posedge clk) begin
    mi[d[3:0] % 10] <= d[12:8];
    q0 <= x0;
    if (d[11]) q1[($unsigned(i3s) << 3) -: 5] <= d[4:0];
    if (d[3]) q2[fp[((18 - i6u) - 4'sd0)] +: 3] <= d[2:0];
  end
endmodule


module case_20202967_u1(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [29:0] o, output [3:0] p);
  reg [5:0] ram1 [0:3]; wire [2:0] ram1_a = (sel ? d : e); wire [2:0] ram1_b = (en ? e : e); wire [5:0] ram1_d = e; wire [5:0] ram1_e = d; reg [5:0] rd2;
  always @(posedge clk) if (en) ram1[ram1_a][1:0] <= ram1_d[1:0];
  always @(posedge clk) if (e[4]) ram1[ram1_a][3:2] <= ram1_d[3:2];
  always @(posedge clk) if (sel) ram1[ram1_a][5:4] <= ram1_d[5:4];
  always @(posedge clk) if ((en & en)) ram1[ram1_b][1:0] <= ram1_e[1:0];
  always @(posedge clk) if (en) ram1[ram1_b][3:2] <= ram1_e[3:2];
  always @(posedge clk) if (e[4]) ram1[ram1_b][5:4] <= ram1_e[5:4];
  always @(posedge clk) rd2 <= ram1[ram1_b];
  reg [5:0] m3; always @(posedge clk) if (sel) m3[3:0] <= (sel ? e : e); always @(posedge clk) if (sel) m3[5:2] <= (rd2 | 6'd5);
  reg a4 = 0; always @(posedge clk) a4 = ~a4;
  reg [5:0] t5; always @(posedge a4) t5 = (rd2 ^ d);
  reg [5:0] q6 = 6'd63;
  always @(posedge a4) if (m3[2]) q6 <= (q6 | 6'd0);
  reg a7 = 0; always @(posedge a4) a7 = ~a7;
  reg [5:0] q8;
  always @(posedge clk) q8 <= (m3[4] ? m3 : rd2);
  assign o = {rd2, m3, t5, q6, q8}; assign p = {en, sel, a4, a7};
endmodule

module case_20202967(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [89:0] o);
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [19:0] w0_q0;
  wire [8:0] w0_q1;
  wire [2:0] w0_q2;
  case_20202967_u0 u0(.clk(clk), .i1u(bus0[11:11]), .i1s(bus0[11:11]), .i2u(bus0[6:5]), .i2s(bus0[1:0]), .i3u(bus0[17:15] ^ {d, e}), .i3s(bus0[5:3]), .i4u(bus0[15:12]), .i4s(bus0[3:0]), .i5u(bus0[17:13]), .i5s(bus0[18:14]), .i6u(bus0[6:1]), .i6s(bus0[10:5] ^ {d, e}), .i7u(bus0[7:1]), .i7s(bus0[17:11]), .n(bus0[23:0]), .by(bus0[10:3]), .fp(bus0[23:16]), .d(bus0[23:0]), .q0(w0_q0), .q1(w0_q1), .q2(w0_q2));
  wire [55:0] bus1 = {w0_q0, w0_q1, w0_q2, bus0};
  wire [29:0] w1_o;
  wire [3:0] w1_p;
  case_20202967_u1 u1(.clk(clk2), .clk2(gate), .rst_n(bus1[55]), .en(bus1[30:30]), .sel(bus1[3:3]), .d(bus1[39:34]), .e(bus1[23:18] ^ {d, e}), .o(w1_o), .p(w1_p));
  assign o = {w1_o, w1_p, bus1};
endmodule
