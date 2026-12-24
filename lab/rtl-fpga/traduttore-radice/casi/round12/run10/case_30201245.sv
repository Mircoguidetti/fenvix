module case_30201245_u0(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input int n, input byte by, input [7:0] fp, input [63:0] d, output reg [19:0] q0, output reg [3:2] q1, output reg [3:0] q2);
  typedef struct packed {logic [2:0] a; logic [4:0] b;} st; typedef enum logic [1:0] {A, B, C, D} en;
  reg [4:0] mi [0:9];
  function [4:0] fz(input [4:0] x); fz = x + 1; endfunction
  reg [0:19] x0;
  reg [3:0] x2;
  always @(posedge clk) begin
    mi[d[3:0] % 10] <= d[12:8];
    x0 = d; x0[(i3u << 1)] = d[40]; x0[(i3u << 1) + 1] = d[41]; x0[((!i2s) | fp[(i4u + 3'd1)])] = ~x0[((!i2s) | fp[(i4u + 3'd1)])];
    q0 <= x0;
    if (d[45]) q1[((-i7s) & 12) -: 2] <= d[1:0];
    x2 = d; x2[((!(by - i7s)) - 2)] = d[40]; x2[((!(by - i7s)) - 2) + 1] = d[41]; x2[$signed(fp[$signed(i3s)])] = ~x2[$signed(fp[$signed(i3s)])];
    q2 <= x2;
  end
endmodule

module case_30201245(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [75:0] o);
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk & open2;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [19:0] w0_q0;
  wire [1:0] w0_q1;
  wire [3:0] w0_q2;
  case_30201245_u0 u0(.clk(gate2), .i1u(bus0[3:3] ^ {d, e}), .i1s(bus0[10:10] ^ {d, e}), .i2u(bus0[11:10] ^ {d, e}), .i2s(bus0[17:16]), .i3u(bus0[13:11]), .i3s(bus0[2:0]), .i4u(bus0[9:6]), .i4s(bus0[5:2]), .i5u(bus0[7:3]), .i5s(bus0[9:5]), .i6u(bus0[13:8]), .i6s(bus0[15:10]), .i7u(bus0[22:16]), .i7s(bus0[15:9]), .n(bus0[23:0]), .by(bus0[9:2]), .fp(bus0[8:1] ^ {d, e}), .d(bus0[23:0]), .q0(w0_q0), .q1(w0_q1), .q2(w0_q2));
  wire [49:0] bus1 = {w0_q0, w0_q1, w0_q2, bus0};
  wire [19:0] w1_q0;
  wire [1:0] w1_q1;
  wire [3:0] w1_q2;
  case_30201245_u0 u1(.clk(gate2), .i1u(bus1[46:46]), .i1s(bus1[45:45]), .i2u(bus1[37:36]), .i2s(bus1[12:11]), .i3u(bus1[4:2] ^ {d, e}), .i3s(bus1[36:34]), .i4u(bus1[7:4]), .i4s(bus1[6:3]), .i5u(bus1[45:41]), .i5s(bus1[5:1] ^ {d, e}), .i6u(bus1[47:42] ^ {d, e}), .i6s(bus1[20:15]), .i7u(bus1[31:25]), .i7s(bus1[10:4] ^ {d, e}), .n(bus1[38:7]), .by(bus1[41:34]), .fp(bus1[38:31]), .d(bus1[49:0]), .q0(w1_q0), .q1(w1_q1), .q2(w1_q2));
  assign o = {w1_q0, w1_q1, w1_q2, bus1};
endmodule
