module case_66803461_u0(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [7:0] ka, input [0:7] kb, input [63:0] d, output reg [3:5] q0, output reg [3:1] q1);

  always @(posedge clk) begin
    q0[{i5s, 1'b0} -: 3] <= d[2:0];
    q1[(i1u >> 1) +: 3] <= d[2:0];
  end
endmodule

module case_66803461_u1(input clk, input [0:0] i1u, input signed [0:0] i1s, input [1:0] i2u, input signed [1:0] i2s, input [2:0] i3u, input signed [2:0] i3s, input [3:0] i4u, input signed [3:0] i4s, input [4:0] i5u, input signed [4:0] i5s, input [5:0] i6u, input signed [5:0] i6s, input [6:0] i7u, input signed [6:0] i7s, input [7:0] ka, input [0:7] kb, input [63:0] d, output reg [3:0] q0, output reg [0:0] q1);
  reg [3:0] m0 [48:16];
  reg [0:0] m1 [59:0];
  always @(posedge clk) begin
    m0[16 + (d[15:8] % 33)] <= d[3:0];
    q0 <= m0[i2s + 1];
    m1[0 + (d[15:8] % 60)] <= d[0:0];
    q1 <= m1[kb[i6u & 7]];
  end
endmodule

module case_66803461_u2_p2 #(parameter N = 4, parameter [3:0] K = 1) (input clk, input [7:0] x, output reg [N-1:0] o);
  reg [N-1:0] t = K;
  generate if (N > 4) begin : g always @(posedge clk) t <= t + x; end else begin : g always @(posedge clk) t <= t - x[3:0]; end endgenerate
  always @(posedge clk) o <= t >> 1;
endmodule
module case_66803461_u2(input clk, input rst, input rst_n, input [0:0] a, input [3:0] b, input signed [3:0] c, input [7:0] d, input signed [7:0] e, input signed [12:0] f, input [31:0] g, output reg [32:0] q0, output reg signed [32:0] q1, output reg signed [7:0] q2, output reg [7:0] q3);
  always @(posedge clk) case (d[7:5]) 3'b000: q0 <= 2; 3'b100: q0 <= ((b >>> 4) + (e ? {f, b} : a)); default: ; endcase
  reg [6:0] r1;
  always @(negedge clk) if (d[3]) r1 <= ((e ? r1 : -4) | (b[3:3] * f)); else if (a) r1 <= r1 + 1;
  always @(posedge clk) q1 <= r1;
  wire [7:0] y2; wire [1:0] z2; case_66803461_u2_p2 #(.N(8)) a2 (clk, d, y2); case_66803461_u2_p2 #(.N(2), .K(1)) b2 (.clk(clk), .x(e), .o(z2));
  always @(posedge clk) q2 <= y2 - z2;
  reg [16:0] x3, y3; always @(posedge clk) begin x3 = ~(d); if ((&(-3) * (7 ? a : g[30:30]))) x3[14:0] = (|(x3) < (5'sd2 != x3)); y3 = x3 - x3; q3 <= y3 >>> 2; end
endmodule

module case_66803461_u3(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [2:0] p);
  wire mclk1 = sel ? clk : clk;
  reg [5:0] q2 = 6'd0;
  always @(posedge mclk1 or negedge rst_n) if (!rst_n) q2 <= 6'd63; else if (!rst_n) q2 <= 6'h2a; else if ((sel | sel)) q2 <= (e ^ 6'h2a);
  reg [1:0] r3_s; always @(posedge mclk1 or negedge rst_n) if (!rst_n) r3_s <= 0; else r3_s <= {r3_s[0], 1'b1}; wire r3 = r3_s[1];
  reg [5:0] s4; always @(e) s4 = e & q2;
  reg [5:0] q5;
  always @(posedge clk or negedge rst_n) if (!rst_n) q5 <= 6'h2a; else q5 <= q5;
  reg [5:0] l6; always_latch if (!rst_n) l6 = 6'h2a; else if (!clk) l6 = (q2 & e);
  reg [5:0] l7; always @* if (!rst_n) l7 = 6'h2a; else if (!clk) l7 = l6;
  reg f8 = 0; always @(posedge clk) f8 <= (~sel);
  wire gclk9 = clk & en;
  reg hold12; always @* if (!clk) hold12 = en; wire gclk11 = clk & hold12;
  reg [5:0] q13;
  always @(posedge clk) if ((~sel)) q13 <= e;
  reg [5:0] q14;
  always @(negedge clk) if (!rst_n) q14 <= 6'h2a; else q14 <= (q14 | 6'd63);
  assign o = {q2, s4, q5, l6, l7, q13, q14}; assign p = {en, sel, f8};
endmodule

module case_66803461(input clk, input clk2, input rst_n, input en, input [15:0] d, input [7:0] e, output [161:0] o);
  reg open2 = 0; always @(negedge clk) open2 <= en; wire gate2 = clk | ~open2;
  wire [23:0] bus0 = {d, e};
  wire [2:0] w0_q0;
  wire [2:0] w0_q1;
  case_66803461_u0 u0(.clk(clk2), .i1u(bus0[15:15]), .i1s(bus0[11:11]), .i2u(bus0[4:3]), .i2s(bus0[1:0]), .i3u(bus0[3:1]), .i3s(bus0[10:8]), .i4u(bus0[6:3]), .i4s(bus0[9:6]), .i5u(bus0[6:2]), .i5s(bus0[17:13]), .i6u(bus0[9:4]), .i6s(bus0[22:17] ^ {d, e}), .i7u(bus0[8:2]), .i7s(bus0[12:6] ^ {d, e}), .ka(bus0[19:12] ^ {d, e}), .kb(bus0[8:1]), .d(bus0[23:0]), .q0(w0_q0), .q1(w0_q1));
  wire [29:0] bus1 = {w0_q0, w0_q1, bus0};
  wire [3:0] w1_q0;
  wire [0:0] w1_q1;
  case_66803461_u1 u1(.clk(clk), .i1u(bus1[18:18]), .i1s(bus1[6:6]), .i2u(bus1[15:14]), .i2s(bus1[6:5]), .i3u(bus1[27:25]), .i3s(bus1[6:4]), .i4u(bus1[26:23]), .i4s(bus1[19:16]), .i5u(bus1[20:16]), .i5s(bus1[4:0] ^ {d, e}), .i6u(bus1[22:17]), .i6s(bus1[16:11] ^ {d, e}), .i7u(bus1[25:19]), .i7s(bus1[29:23]), .ka(bus1[28:21] ^ {d, e}), .kb(bus1[17:10]), .d(bus1[29:0]), .q0(w1_q0), .q1(w1_q1));
  wire [34:0] bus2 = {w1_q0, w1_q1, bus1};
  wire [32:0] w2_q0;
  wire [32:0] w2_q1;
  wire [7:0] w2_q2;
  wire [7:0] w2_q3;
  case_66803461_u2 u2(.clk(clk), .rst(~rst_n), .rst_n(rst_n), .a(bus2[16:16]), .b(bus2[16:13]), .c(bus2[21:18] ^ {d, e}), .d(bus2[26:19]), .e(bus2[26:19]), .f(bus2[24:12]), .g(bus2[34:3]), .q0(w2_q0), .q1(w2_q1), .q2(w2_q2), .q3(w2_q3));
  wire [116:0] bus3 = {w2_q0, w2_q1, w2_q2, w2_q3, bus2};
  wire [41:0] w3_o;
  wire [2:0] w3_p;
  case_66803461_u3 u3(.clk(clk), .clk2(gate2), .rst_n(bus3[86]), .en(bus3[107:107]), .sel(bus3[62:62]), .d(bus3[94:89]), .e(bus3[64:59]), .o(w3_o), .p(w3_p));
  assign o = {w3_o, w3_p, bus3};
endmodule
