
module case_10206530_u0(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [11:0] o, output [5:0] p);
  wire r1 = rst_n | en;
  wire [3:0] k2;
  assign k2[2] = en | k2[1];
  assign k2[0] = sel & sel;
  assign k2[3] = sel & k2[2];
  assign k2[1] = e[2] | k2[0];
  reg [2:0] a3_n = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a3_n = 0; else a3_n = a3_n + 1; wire a3 = a3_n[1];
  reg [5:0] ram4 [0:7]; wire [2:0] ram4_a = e; wire [2:0] ram4_b = d; wire [5:0] ram4_d = (d & 6'h2a); wire [5:0] ram4_e = e; reg [5:0] rd5;
  integer ram4_ia; always @(posedge a3) begin if (((k2[1] & sel) | k2[1])) for (ram4_ia = 0; ram4_ia < 3; ram4_ia = ram4_ia + 1) if (e[ram4_ia]) ram4[ram4_a][ram4_ia * 2 +: 2] <= ram4_d[ram4_ia * 2 +: 2]; rd5 <= ram4[ram4_a]; end
  integer ram4_ib; always @(posedge clk) begin if ((en ^ (e[1] | d[2]))) for (ram4_ib = 0; ram4_ib < 3; ram4_ib = ram4_ib + 1) if (d[ram4_ib]) ram4[ram4_b][ram4_ib * 2 +: 2] <= ram4_e[ram4_ib * 2 +: 2]; end
  reg f6; always @(posedge clk or negedge rst_n) if (!rst_n) f6 <= 0; else f6 <= d[4];
  reg [5:0] q7 = 6'h2a;
  always @(posedge clk or negedge rst_n) if (!rst_n) q7 <= e; else q7 <= (f6 ? e : rd5);
  assign o = {rd5, q7}; assign p = {en, sel, k2[1], k2[3], a3, f6};
endmodule

module case_10206530_u1(input clk, input [0:0] a1, input [2:0] a3, input [4:0] a5, input [7:0] a8, input [32:0] a33, input signed [0:0] s1, input signed [2:0] s3, input signed [4:0] s5, input signed [7:0] s8, input signed [32:0] s33, output reg signed [10:0] q0, output reg [10:0] q1, output reg signed [31:0] q2, output reg signed [5:0] q3, output reg [10:0] q4, output reg signed [5:0] q5);
  localparam [0:0] P0 = ('0 >>> 0);
  localparam signed [0:0] P1 = {7'(33'sh102ea13ab), 7'((2'sh3 !== 4'd0))};
  localparam P2 = P1;
  always @(posedge clk) begin
    q0 <= s5 ? ({9'('0), 3'((P0 * P2))} - (3'sh7 < P2)) : s5;
    case (a3) 32'h8ff54293: q1 <= a1; P0: q1 <= shortint'(2'sd0); default: q1 <= 3'h5; endcase
    q2 <= ((~(P0) << 6) | (((P2 == P0) >> '0) <= 6'she));
    q3 <= ((3'sh6 > P0) < $signed(^(16'd0)));
    q4 <= s33 ? int'((((P0 >>> 16'd0) ? 2 : (33'd0 ? P2 : 2'sh3)) >> 2'd0)) : (((signed'('0) & 58) ? (|(P1) <= 3'h6) : (-(5'd0) < 8'sd0)) >>> 6'sh14);
    q5 <= (133 | (3'sh4 ? ~|(5'd0) : {5'(100), 5'(33'sd0)})) > a5;
  end
endmodule

interface Mu2(input c, input [5:0] x);
  reg [5:0] q; reg [1:0] n = 0; always @(posedge c) begin n = n + 1; if (n[0]) q <= x ^ 6'd63; end
endinterface
module case_10206530_u2(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [17:0] o, output [5:0] p); // verilator no_inline_module

  reg a1 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a1 = 0; else if ((en ^ en)) a1 = ~a1;
  Mu2 u2(.c(clk2), .x(e)); wire [5:0] u2_y = u2.q; wire u2_k = u2.n[1];
  wire b3 = (d[0] | en);
  reg [1:0] r4_s; always @(posedge clk or negedge rst_n) if (!rst_n) r4_s <= 0; else r4_s <= {r4_s[0], 1'b1}; wire r4 = r4_s[1];
  reg [2:0] a5_n = 0; always @(posedge clk or negedge rst_n) if (!rst_n) a5_n = 0; else a5_n = a5_n + 1; wire a5 = a5_n[0];
  reg [5:0] q6;
  always @(posedge clk) q6 <= e;
  reg [5:0] q7;
  always @(posedge clk or negedge r4) if (!r4) q7 <= e; else q7 <= (d - 6'd0);
  assign o = {u2_y, q6, q7}; assign p = {en, sel, a1, u2_k, b3, a5};
endmodule

module case_10206530(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [142:0] o);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg open; always @* if (!clk) open = en; wire gate = clk & open;
  reg [1:0] late; always @(posedge clk or negedge rst_n) if (!rst_n) late <= 0; else late <= {late[0], 1'b1};
  wire [23:0] bus0 = {d, e};
  wire [11:0] w0_o;
  wire [5:0] w0_p;
  case_10206530_u0 u0(.clk(clk), .clk2(clk2), .rst_n(rst_n), .en(bus0[3:3]), .sel(bus0[1:1] ^ {d, e}), .d(bus0[16:11]), .e(bus0[13:8]), .o(w0_o), .p(w0_p));
  wire [41:0] bus1 = {w0_o, w0_p, bus0};
  wire [10:0] w1_q0;
  wire [10:0] w1_q1;
  wire [31:0] w1_q2;
  wire [5:0] w1_q3;
  wire [10:0] w1_q4;
  wire [5:0] w1_q5;
  case_10206530_u1 u1(.clk(half), .a1(bus1[14:14] ^ {d, e}), .a3(bus1[14:12] ^ {d, e}), .a5(bus1[6:2]), .a8(bus1[9:2]), .a33(bus1[41:9]), .s1(bus1[7:7]), .s3(bus1[39:37]), .s5(bus1[24:20] ^ {d, e}), .s8(bus1[17:10] ^ {d, e}), .s33(bus1[33:1]), .q0(w1_q0), .q1(w1_q1), .q2(w1_q2), .q3(w1_q3), .q4(w1_q4), .q5(w1_q5));
  wire [118:0] bus2 = {w1_q0, w1_q1, w1_q2, w1_q3, w1_q4, w1_q5, bus1};
  wire [17:0] w2_o;
  wire [5:0] w2_p;
  case_10206530_u2 u2(.clk(gate), .clk2(gate), .rst_n(rst_n), .en(bus2[22:22]), .sel(bus2[109:109]), .d(bus2[71:66]), .e(bus2[36:31] ^ {d, e}), .o(w2_o), .p(w2_p));
  wire some2 = w2_o[0];
  assign o = {w2_o, w2_p, bus2};
endmodule
