module case_30200124_u0(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input int n, input byte by, input [7:0] fp, input [63:0] d, output reg [5:16] q0, output reg [6:0] q1, output reg signed [0:8] q2); // verilator no_inline_module

  typedef struct packed {logic [2:0] a; logic [4:0] b;} st; typedef enum logic [1:0] {A, B, C, D} en;
  reg [4:0] mi [0:9];
  function [4:0] fz(input [4:0] x); fz = x + 1; endfunction
  reg [11:5] x1;
  always @(*) begin x1 = 7'd0; x1[i7u] = 1; x1[(i2s >> i5u)] = d[45]; end
  always @(posedge clk) begin
    mi[d[3:0] % 10] <= d[12:8];
    if (d[45]) q0[n +: 1] <= d[0:0];
    q1 <= x1;
    if (d[21]) q2[((i1u && fp[i6s]) >>> 2) -: 3] <= d[2:0];
  end
endmodule


module case_30200124_u1(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [17:0] o, output [3:0] p, output logic [5:0] o_v2 [0:3]);
  wire r1 = rst_n & ((d[0] | en) ^ sel);
  reg [5:0] v2 [0:3], v2_d [0:3]; always_comb begin v2_d = v2; if (e[5]) v2_d[e[1:0]] = v2_d[e[1:0]] + 1; if (e[0]) v2_d[e[1:0]] = (sel ? d : d); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) v2 <= '{default: 0}; else v2 <= v2_d; assign o_v2 = v2;
  reg [2:0] a3_n = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a3_n = 0; else a3_n = a3_n + 1; wire a3 = a3_n[1];
  reg [5:0] q4 = 6'd63;
  always @(negedge a3) q4 <= ((~sel) ? e : d);
  reg f5 = 0; always @(posedge a3) f5 <= sel;
  reg [5:0] q6;
  always @(negedge clk) if (!rst_n) q6 <= 6'h2a; else q6 <= (q4 ^ e);
  assign o = {v2[3], q4, q6}; assign p = {en, sel, a3, f5};
endmodule

module case_30200124_u2(input clk, input rst, input rst_n, input [0:0] a, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [31:0] g, output reg [32:0] q0, output reg signed [2:0] q1, output reg [2:0] q2, output reg [2:0] q3);
  wire [8:0] h0; wire signed [2:0] l0; assign {h0, l0} = ((c < f) << 0);
  always @(posedge clk) q0 <= h0 - l0;
  genvar i1; wire [7:0] v1; generate for (i1 = 0; i1 < 4; i1 = i1 + 1) begin : g1
    reg [1:0] r = 3; always @(posedge clk) if (d[i1]) r <= d >> i1;
    end endgenerate
  always @(posedge clk) q1 <= {g1[3].r, g1[2].r, g1[1].r, g1[0].r};
  reg [15:0] r2;
  always @(posedge clk) if (rst) r2 <= 16'd46856; else begin r2[11:0] <= ((d | a) & 4'd5); if (a) r2[15:12] <= $signed(e); end
  always @(posedge clk) q2 <= r2;
  typedef enum logic [2:0] {S3A = 2, S3B = 5, S3C = 7, S3D = 6} t3; t3 s3, n3;
  always_comb begin n3 = s3; case (s3) S3C: if (((b[3:2] < 5'sd7) >= (c[2:2] >= b))) n3 = S3B; S3D: if ((5'sd5 ? (f[7:7] | a) : d)) n3 = S3B; S3B: if (4'd15) n3 = S3A; default: ; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) s3 <= S3A; else s3 <= n3;
  always_ff @(posedge clk) q3 <= s3 == S3C ? (~(g) + (c ? f[12:7] : d[7:7])) : s3;
endmodule

module case_30200124(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [137:0] o);
  wire [23:0] bus0 = {d, e};
  wire [11:0] w0_q0;
  wire [6:0] w0_q1;
  wire [8:0] w0_q2;
  case_30200124_u0 u0(.clk(clk), .i1u(bus0[18:18]), .i1s(bus0[21:21]), .i2u(bus0[13:12] ^ {d, e}), .i2s(bus0[6:5] ^ {d, e}), .i3u(bus0[21:19]), .i3s(bus0[22:20] ^ {d, e}), .i4u(bus0[3:0]), .i4s(bus0[3:0]), .i5u(bus0[15:11]), .i5s(bus0[15:11]), .i6u(bus0[11:6] ^ {d, e}), .i6s(bus0[19:14]), .i7u(bus0[15:9]), .i7s(bus0[10:4] ^ {d, e}), .n(bus0[23:0]), .by(bus0[17:10]), .fp(bus0[15:8]), .d(bus0[23:0]), .q0(w0_q0), .q1(w0_q1), .q2(w0_q2));
  wire [51:0] bus1 = {w0_q0, w0_q1, w0_q2, bus0};
  wire [17:0] w1_o;
  wire [3:0] w1_p;
  case_30200124_u1 u1(.clk(clk2), .clk2(clk2), .rst_n(rst_n), .en(bus1[45:45]), .sel(bus1[47:47]), .d(bus1[10:5]), .e(bus1[43:38] ^ {d, e}), .o(w1_o), .p(w1_p), .o_v2());
  wire [73:0] bus2 = {w1_o, w1_p, bus1};
  wire [32:0] w2_q0;
  wire [2:0] w2_q1;
  wire [2:0] w2_q2;
  wire [2:0] w2_q3;
  case_30200124_u2 u2(.clk(clk), .rst(~rst_n), .rst_n(rst_n), .a(bus2[60:60]), .b(bus2[58:55]), .c(bus2[30:27]), .d(bus2[33:26] ^ {d, e}), .e(bus2[38:31]), .f(bus2[16:4]), .g(bus2[34:3]), .q0(w2_q0), .q1(w2_q1), .q2(w2_q2), .q3(w2_q3));
  wire some2 = w2_q0[0];
  wire [115:0] bus3 = {w2_q0, w2_q1, w2_q2, w2_q3, bus2};
  wire [17:0] w3_o;
  wire [3:0] w3_p;
  case_30200124_u1 u3(.clk(some2), .clk2(some2), .rst_n(rst_n), .en(bus3[111:111]), .sel(bus3[6:6]), .d(bus3[93:88]), .e(bus3[44:39] ^ {d, e}), .o(w3_o), .p(w3_p), .o_v2());
  assign o = {w3_o, w3_p, bus3};
endmodule
